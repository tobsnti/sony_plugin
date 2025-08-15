import Foundation
import ImageCaptureCore
import UIKit

/// Sony Live View Streamer using PTP protocol for real camera communication
class SonyLiveViewStreamer {
    
    // MARK: - Properties
    private let session: SonyPTPSession
    private var isStreaming = false
    private var frameCallback: ((Data) -> Void)?
    private var streamingTask: Task<Void, Never>?
    private let streamingQueue = DispatchQueue(label: "sony.liveview.streaming", qos: .userInitiated)
    
    // PTP Live View constants
    private let LIVE_VIEW_HANDLE: UInt32 = 0xFFFFC002
    private let FRAME_RATE: TimeInterval = 1.0 / 30.0 // 30 FPS
    private let MAX_FRAME_SIZE: Int = 1024 * 1024 // 1MB max frame size
    
    // Performance monitoring
    private var frameCount: Int = 0
    private var lastFrameTime: Date = Date()
    private var averageFrameTime: TimeInterval = 0.033 // 30 FPS default
    
    init(session: SonyPTPSession) {
        self.session = session
        print("SonyLiveViewStreamer: Initialized with session: \(session.sessionId)")
    }
    
    deinit {
        stopStreaming()
    }
    
    // MARK: - Streaming Control
    
    /// Start live view streaming using PTP protocol
    func startStreaming(frameCallback: @escaping (Data) -> Void) async throws {
        print("SonyLiveViewStreamer: Starting PTP live view streaming...")
        
        guard !isStreaming else {
            print("SonyLiveViewStreamer: Already streaming")
            return
        }
        
        self.frameCallback = frameCallback
        isStreaming = true
        
        // Start streaming task
        streamingTask = Task {
            await streamLiveViewFrames()
        }
        
        print("SonyLiveViewStreamer: PTP live view streaming started")
    }
    
    /// Stop live view streaming
    func stopStreaming() {
        print("SonyLiveViewStreamer: Stopping PTP live view streaming...")
        
        isStreaming = false
        streamingTask?.cancel()
        streamingTask = nil
        frameCallback = nil
        
        print("SonyLiveViewStreamer: PTP live view streaming stopped")
    }
    
    // MARK: - PTP Live View Streaming
    
    /// Stream live view frames using PTP GetObject protocol
    private func streamLiveViewFrames() async {
        print("SonyLiveViewStreamer: Starting PTP live view frame streaming...")
        
        frameCount = 0
        lastFrameTime = Date()
        
        while isStreaming {
            do {
                // Get live view frame using PTP GetObject
                let frameData = try await getLiveViewFrameFromCamera()
                
                // Update performance metrics
                updatePerformanceMetrics()
                
                // Send frame to callback
                frameCallback?(frameData)
                
                // Wait for next frame (30 FPS)
                try await Task.sleep(nanoseconds: UInt64(FRAME_RATE * 1_000_000_000))
                
            } catch {
                print("SonyLiveViewStreamer: Error getting live view frame: \(error)")
                
                // Send error frame
                let errorFrame = createErrorFrame()
                frameCallback?(errorFrame)
                
                // Wait before retry
                try? await Task.sleep(nanoseconds: UInt64(FRAME_RATE * 1_000_000_000))
            }
        }
        
        print("SonyLiveViewStreamer: PTP live view frame streaming ended")
    }
    
    /// Get live view frame from camera using PTP GetObject
    private func getLiveViewFrameFromCamera() async throws -> Data {
        print("SonyLiveViewStreamer: Getting live view frame via PTP GetObject...")
        
        // Create PTP GetObject command for live view handle
        let command = createGetObjectCommand(handle: LIVE_VIEW_HANDLE)
        
        // Send command to camera
        let response = try await session.sendPTPCommand(command)
        
        // Parse response and extract frame data
        let frameData = try parseGetObjectResponse(response)
        
        print("SonyLiveViewStreamer: Received live view frame: \(frameData.count) bytes")
        
        return frameData
    }
    
    /// Create PTP GetObject command
    private func createGetObjectCommand(handle: UInt32) -> Data {
        var command = Data()
        
        // PTP command header - use big-endian for PTP protocol
        let length: UInt32 = 16
        command.append(contentsOf: withUnsafeBytes(of: length.bigEndian) { Array($0) })
        
        // Container type: Command
        command.append(contentsOf: withUnsafeBytes(of: UInt16(0x0001).bigEndian) { Array($0) })
        
        // Command code: GetObject
        command.append(contentsOf: withUnsafeBytes(of: UInt16(0x1009).bigEndian) { Array($0) })
        
        // Transaction ID
        let transactionID: UInt32 = UInt32.random(in: 1...0xFFFFFFFF)
        command.append(contentsOf: withUnsafeBytes(of: transactionID.bigEndian) { Array($0) })
        
        // Object handle
        command.append(contentsOf: withUnsafeBytes(of: handle.bigEndian) { Array($0) })
        
        print("SonyLiveViewStreamer: Created GetObject command for handle: 0x\(String(format: "%08X", handle))")
        
        return command
    }
    
    /// Parse GetObject response and extract frame data
    private func parseGetObjectResponse(_ response: Data) throws -> Data {
        print("SonyLiveViewStreamer: Parsing GetObject response: \(response.count) bytes")
        
        guard response.count >= 12 else {
            throw SonyPTPSessionError.invalidResponse
        }
        
        let bytes = Array(response)
        
        // Parse response header
        let length = (UInt32(bytes[0]) << 24) | (UInt32(bytes[1]) << 16) | (UInt32(bytes[2]) << 8) | UInt32(bytes[3])
        let containerType = (UInt16(bytes[4]) << 8) | UInt16(bytes[5])
        let responseCode = (UInt16(bytes[6]) << 8) | UInt16(bytes[7])
        
        print("SonyLiveViewStreamer: Response - Length: \(length), Type: 0x\(String(format: "%04X", containerType)), Code: 0x\(String(format: "%04X", responseCode))")
        
        // Check if this is a data response
        guard containerType == 0x0002 && responseCode == 0x1009 else {
            print("SonyLiveViewStreamer: Invalid response type or code")
            throw SonyPTPSessionError.invalidResponse
        }
        
        // Extract frame data (skip 12-byte header)
        guard response.count > 12 else {
            print("SonyLiveViewStreamer: Response too short")
            throw SonyPTPSessionError.invalidResponse
        }
        
        let frameData = response.dropFirst(12)
        
        // Validate frame data
        guard frameData.count > 0 && frameData.count <= MAX_FRAME_SIZE else {
            print("SonyLiveViewStreamer: Invalid frame size: \(frameData.count)")
            throw SonyPTPSessionError.invalidResponse
        }
        
        // Check if frame data looks like JPEG (more robust validation)
        guard frameData.count >= 2 else {
            print("SonyLiveViewStreamer: Frame data too short for JPEG validation")
            throw SonyPTPSessionError.invalidResponse
        }
        
        let firstByte = frameData[frameData.startIndex]
        let secondByte = frameData[frameData.startIndex + 1]
        
        guard firstByte == 0xFF && secondByte == 0xD8 else {
            print("SonyLiveViewStreamer: Frame data is not valid JPEG (header: 0x\(String(format: "%02X%02X", firstByte, secondByte)))")
            throw SonyPTPSessionError.invalidResponse
        }
        
        print("SonyLiveViewStreamer: Successfully parsed live view frame: \(frameData.count) bytes")
        
        return Data(frameData)
    }
    
    /// Update performance metrics
    private func updatePerformanceMetrics() {
        frameCount += 1
        let currentTime = Date()
        let frameTime = currentTime.timeIntervalSince(lastFrameTime)
        lastFrameTime = currentTime
        
        // Calculate average frame time
        averageFrameTime = (averageFrameTime * 0.9) + (frameTime * 0.1)
        
        // Log performance every 30 frames
        if frameCount % 30 == 0 {
            let fps = 1.0 / averageFrameTime
            print("SonyLiveViewStreamer: Performance - Frames: \(frameCount), FPS: \(String(format: "%.1f", fps)), Avg Frame Time: \(String(format: "%.3f", averageFrameTime))s")
            
            // Warn if frame rate is too low
            if fps < 15.0 {
                print("SonyLiveViewStreamer: Warning - Low frame rate: \(String(format: "%.1f", fps)) FPS")
            }
        }
    }
    
    /// Create error frame when camera communication fails
    private func createErrorFrame() -> Data {
        print("SonyLiveViewStreamer: Creating error frame")
        
        // Create a simple error frame
        let frameWidth = 640
        let frameHeight = 480
        let quality: Float = 0.8
        
        // Create error frame with red background
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        
        guard let context = CGContext(data: nil, 
                                    width: frameWidth, 
                                    height: frameHeight, 
                                    bitsPerComponent: 8, 
                                    bytesPerRow: frameWidth * 4, 
                                    space: colorSpace, 
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            return createMinimalValidJPEG()
        }
        
        // Red background for error
        let errorColor = UIColor.red
        context.setFillColor(errorColor.cgColor)
        context.fill(CGRect(x: 0, y: 0, width: frameWidth, height: frameHeight))
        
        // Add error text
        let textColor = UIColor.white
        context.setFillColor(textColor.cgColor)
        
        // Add error background
        let errorBackgroundColor = UIColor.black.withAlphaComponent(0.7)
        context.setFillColor(errorBackgroundColor.cgColor)
        
        let errorRect = CGRect(x: 10, y: 10, width: 300, height: 60)
        context.fill(errorRect)
        
        // Add text rectangles to represent error message
        context.setFillColor(textColor.cgColor)
        
        let textRect1 = CGRect(x: 15, y: 15, width: 290, height: 20)
        let textRect2 = CGRect(x: 15, y: 35, width: 290, height: 20)
        
        context.fill(textRect1)
        context.fill(textRect2)
        
        guard let image = context.makeImage() else {
            return createMinimalValidJPEG()
        }
        
        // Convert to JPEG data
        guard let jpegData = UIImage(cgImage: image).jpegData(compressionQuality: CGFloat(quality)) else {
            return createMinimalValidJPEG()
        }
        
        return jpegData
    }
    
    /// Create minimal valid JPEG
    private func createMinimalValidJPEG() -> Data {
        // Create a minimal JPEG that's valid but very small
        var jpegData = Data()
        
        // JPEG SOI marker
        jpegData.append(contentsOf: [0xFF, 0xD8])
        
        // JPEG APP0 marker
        jpegData.append(contentsOf: [0xFF, 0xE0])
        
        // Length (16 bytes)
        jpegData.append(contentsOf: [0x00, 0x10])
        
        // "JFIF" identifier
        jpegData.append(contentsOf: [0x4A, 0x46, 0x49, 0x46, 0x00])
        
        // Version 1.1
        jpegData.append(contentsOf: [0x01, 0x01])
        
        // Units: none
        jpegData.append(contentsOf: [0x00])
        
        // Density: 1x1
        jpegData.append(contentsOf: [0x00, 0x01, 0x00, 0x01])
        
        // No thumbnail
        jpegData.append(contentsOf: [0x00, 0x00])
        
        // JPEG EOI marker
        jpegData.append(contentsOf: [0xFF, 0xD9])
        
        return jpegData
    }
}
