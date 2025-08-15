import Foundation
import ImageCaptureCore

/// Sony PTP 2.0 Manager - PHASE 1: Rock-Solid Connection Implementation
/// 
/// This is a minimal, isolated implementation focused ONLY on establishing
/// a reliable PTP connection with the Sony camera. No Flutter integration,
/// no complex abstractions - just pure, reliable USB communication.
class SonyPTPManager: NSObject, ICDeviceBrowserDelegate {
    
    // MARK: - Properties
    private var deviceBrowser: ICDeviceBrowser?
    private var discoveredDevices: [ICDevice] = []
    var currentSession: SonyPTPSession?
    
    // MARK: - Singleton
    static let shared = SonyPTPManager()
    
    private override init() {
        super.init()
        setupDeviceBrowser()
    }
    
    // MARK: - Device Browser Setup
    
    private func setupDeviceBrowser() {
        deviceBrowser = ICDeviceBrowser()
        deviceBrowser?.delegate = self
        deviceBrowser?.browsedDeviceTypeMask = ICDeviceTypeMask.camera
        
        // Start browsing immediately
        deviceBrowser?.start()
    }
    
    // MARK: - PHASE 1: Rock-Solid Connection Implementation
    
    /// PHASE 1: Discover Sony PTP devices - MINIMAL IMPLEMENTATION
    func discoverPTPDevices() async throws -> [SonyPtpDevice] {
        print("PHASE 1: Starting Sony device discovery...")
        
        // Wait for devices to be discovered with timeout
        return await withCheckedContinuation { continuation in
            DispatchQueue.main.async {
                // Wait up to 10 seconds for device discovery
                var attempts = 0
                let maxAttempts = 100 // 10 seconds with 100ms intervals
                
                func checkForDevices() {
                    attempts += 1
                    
                    print("PHASE 1: Discovery attempt \(attempts)/\(maxAttempts) - Found \(self.discoveredDevices.count) raw devices")
                    
                    let devices = self.convertToPtpDevices()
                    if !devices.isEmpty || attempts >= maxAttempts {
                        print("PHASE 1: Device discovery completed - found \(devices.count) devices")
                        continuation.resume(returning: devices)
                    } else {
                        // Try again after 100ms
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            checkForDevices()
                        }
                    }
                }
                
                // Start checking after initial delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    checkForDevices()
                }
            }
        }
    }
    

    
    private func convertToPtpDevices() -> [SonyPtpDevice] {
        var ptpDevices: [SonyPtpDevice] = []
        
        for device in discoveredDevices {
            if isSonyCamera(device) {
                let ptpDevice = createPTPDevice(from: device)
                ptpDevices.append(ptpDevice)
                print("PHASE 1: Found Sony PTP device: \(ptpDevice.name)")
            }
        }
        
        return ptpDevices
    }
    
    /// Check if device is a Sony camera - SIMPLIFIED LOGIC
    private func isSonyCamera(_ device: ICDevice) -> Bool {
        guard let name = device.name else { return false }
        
        // Check if it's a camera device with PTP support
        let isCamera = true // We're browsing camera devices
        let hasPTPSupport = device.capabilities.contains("ICCameraDeviceCanAcceptPTPCommands")
        
        // Check if it might be a Sony camera
        let nameLower = name.lowercased()
        let isSonyLike = nameLower.contains("sony") || nameLower.contains("zv-e10") || 
                        nameLower.contains("a7") || nameLower.contains("a9") ||
                        nameLower.contains("alpha")
        
        let shouldAccept = (isCamera && hasPTPSupport) || isSonyLike
        
        print("PHASE 1: Device \(name) - Camera: \(isCamera), Sony-like: \(isSonyLike), PTP: \(hasPTPSupport), Accept: \(shouldAccept)")
        
        return shouldAccept
    }
    
    /// Create PTP device from ICDevice
    private func createPTPDevice(from device: ICDevice) -> SonyPtpDevice {
        return SonyPtpDevice(
            id: device.name ?? UUID().uuidString,
            name: device.name ?? "Unknown Camera",
            connectionType: .usb,
            ipAddress: nil,
            port: nil,
            manufacturer: "Sony",
            model: device.name ?? "Unknown Model",
            capabilities: ["ptp", "liveview", "capture"]
        )
    }
    
    /// PHASE 1: Connect to Sony device with EXACT PTP 2.0 handshake
    func connectToDevice(deviceId: String) async throws -> SonyPTPSession {
        print("PHASE 1: Connecting to Sony device: \(deviceId)")
        
        // Find the ICDevice
        guard let device = discoveredDevices.first(where: { $0.name == deviceId }) else {
            throw SonyPTPError.deviceNotFound
        }
        
        // Create Sony PTP session
        let session = SonyPTPSession(device: device)
        
        // PHASE 1: Open session FIRST before PTP handshake
        print("PHASE 1: Opening session before PTP handshake...")
        try await session.connect()
        
        // PHASE 1: Perform EXACT Sony PTP 2.0 handshake
        try await performExactSonyPTPHandshake(session: session)
        
        // Store session
        currentSession = session
        
        print("PHASE 1: Successfully connected to \(deviceId)")
        return session
    }
    
    /// PHASE 1: Perform EXACT Sony PTP 2.0 four-phase handshake
    /// This implements the exact sequence from the Sony specification:
    /// 1. SDIO_Connect (Op-Code 0x9201) with PhaseType=0x01
    /// 2. SDIO_Connect (Op-Code 0x9201) with PhaseType=0x02
    /// 3. SDIO_GetExtDeviceInfo (Op-Code 0x9202)
    /// 4. SDIO_Connect (Op-Code 0x9201) with PhaseType=0x03
    private func performExactSonyPTPHandshake(session: SonyPTPSession) async throws {
        print("PHASE 1: Starting EXACT Sony PTP 2.0 handshake...")
        
        // Phase 1: SDIO_Connect (Op-Code 0x9201) with PhaseType=0x01
        print("PHASE 1: Phase 1 - SDIO_Connect (Op-Code 0x9201, PhaseType=0x01)")
        let phase1Command = createPTPCommand(code: 0x9201, phaseType: 0x01)
        let phase1Response = try await session.sendPTPCommand(phase1Command)
        
        guard isSuccessfulResponse(phase1Response) else {
            print("PHASE 1: Phase 1 failed - response: \(SimplePTPCommand.getErrorDescription(from: phase1Response))")
            throw SonyPTPError.handshakeFailed("Phase 1 failed: SDIO_Connect with PhaseType=0x01")
        }
        print("PHASE 1: Phase 1 completed successfully")
        
        // Phase 2: SDIO_Connect (Op-Code 0x9201) with PhaseType=0x02
        print("PHASE 1: Phase 2 - SDIO_Connect (Op-Code 0x9201, PhaseType=0x02)")
        let phase2Command = createPTPCommand(code: 0x9201, phaseType: 0x02)
        let phase2Response = try await session.sendPTPCommand(phase2Command)
        
        guard isSuccessfulResponse(phase2Response) else {
            print("PHASE 1: Phase 2 failed - response: \(SimplePTPCommand.getErrorDescription(from: phase2Response))")
            throw SonyPTPError.handshakeFailed("Phase 2 failed: SDIO_Connect with PhaseType=0x02")
        }
        print("PHASE 1: Phase 2 completed successfully")
        
        // Phase 3: SDIO_GetExtDeviceInfo (Op-Code 0x9202) - MUST be between Phase 2 and Phase 4
        print("PHASE 1: Phase 3 - SDIO_GetExtDeviceInfo (Op-Code 0x9202)")
        let deviceInfoCommand = createPTPCommand(code: 0x9202)
        let deviceInfoResponse = try await session.sendPTPCommand(deviceInfoCommand)
        
        guard isSuccessfulResponse(deviceInfoResponse) else {
            print("PHASE 1: Device info failed - response: \(SimplePTPCommand.getErrorDescription(from: deviceInfoResponse))")
            throw SonyPTPError.handshakeFailed("Device info failed: SDIO_GetExtDeviceInfo")
        }
        
        // Validate SDIExtensionVersion from response
        let extensionVersion = try parseSDIExtensionVersion(from: deviceInfoResponse)
        guard extensionVersion == 0x00C8 else {
            print("PHASE 1: Invalid SDIExtensionVersion: 0x\(String(format: "%04X", extensionVersion)), expected 0x00C8")
            throw SonyPTPError.handshakeFailed("Invalid SDIExtensionVersion: expected 0x00C8, got 0x\(String(format: "%04X", extensionVersion))")
        }
        print("PHASE 1: SDIExtensionVersion validated: 0x\(String(format: "%04X", extensionVersion))")
        
        // Phase 4: SDIO_Connect (Op-Code 0x9201) with PhaseType=0x03
        print("PHASE 1: Phase 4 - SDIO_Connect (Op-Code 0x9201, PhaseType=0x03)")
        let phase4Command = createPTPCommand(code: 0x9201, phaseType: 0x03)
        let phase4Response = try await session.sendPTPCommand(phase4Command)
        
        guard isSuccessfulResponse(phase4Response) else {
            print("PHASE 1: Phase 4 failed - response: \(SimplePTPCommand.getErrorDescription(from: phase4Response))")
            throw SonyPTPError.handshakeFailed("Phase 4 failed: SDIO_Connect with PhaseType=0x03")
        }
        print("PHASE 1: Phase 4 completed successfully")
        
        print("PHASE 1: Sony PTP 2.0 handshake completed successfully - all phases validated")
    }
    
    /// Create PTP command with exact Sony specification format
    private func createPTPCommand(code: UInt16, phaseType: UInt16? = nil) -> Data {
        var command = Data()
        
        // PTP command header - use big-endian for PTP protocol
        let length: UInt32 = phaseType != nil ? 16 : 12
        command.append(contentsOf: withUnsafeBytes(of: length.bigEndian) { Array($0) })
        
        // Container type: Command (big-endian)
        command.append(contentsOf: withUnsafeBytes(of: UInt16(0x0001).bigEndian) { Array($0) })
        
        // Command code (big-endian)
        command.append(contentsOf: withUnsafeBytes(of: code.bigEndian) { Array($0) })
        
        // Transaction ID (big-endian)
        let transactionID: UInt32 = UInt32.random(in: 1...0xFFFFFFFF)
        command.append(contentsOf: withUnsafeBytes(of: transactionID.bigEndian) { Array($0) })
        
        // Phase type (if provided) - big-endian
        if let phaseType = phaseType {
            command.append(contentsOf: withUnsafeBytes(of: phaseType.bigEndian) { Array($0) })
        }
        
        print("PHASE 1: Created PTP command - Length: \(length), Code: 0x\(String(format: "%04X", code)), TransactionID: \(transactionID)")
        
        return command
    }
    
    /// Check if response is successful - EXACT PTP protocol validation
    private func isSuccessfulResponse(_ response: Data) -> Bool {
        guard response.count >= 8 else { 
            print("PHASE 1: Response too short: \(response.count) bytes")
            return false 
        }
        
        // Parse response code safely - PTP uses big-endian
        let bytes = Array(response)
        let responseCode = (UInt16(bytes[6]) << 8) | UInt16(bytes[7])
        
        print("PHASE 1: Response code: 0x\(String(format: "%04X", responseCode))")
        
        // For data responses (like SDIO_GetExtDeviceInfo), the response code is the command code
        if responseCode == 0x9202 {
            print("PHASE 1: Data response for SDIO_GetExtDeviceInfo - successful")
            return true
        }
        
        // Accept both OK (0x2001) and success responses
        return responseCode == 0x2001 || responseCode == 0x2000 // PTP Response OK or Success
    }
    
    /// Parse SDIExtensionVersion from SDIO_GetExtDeviceInfo response
    private func parseSDIExtensionVersion(from response: Data) throws -> UInt16 {
        guard response.count >= 16 else {
            throw SonyPTPError.handshakeFailed("Device info response too short: \(response.count) bytes")
        }
        
        // For data responses, the SDIExtensionVersion is in the payload data
        // The response structure is: [12-byte header][payload data]
        // SDIExtensionVersion is the first 2 bytes of the payload (big-endian)
        let payloadStart = 12
        guard response.count >= payloadStart + 2 else {
            throw SonyPTPError.handshakeFailed("Device info payload too short")
        }
        
        let bytes = Array(response)
        let version = (UInt16(bytes[payloadStart]) << 8) | UInt16(bytes[payloadStart + 1])
        
        print("PHASE 1: Parsed SDIExtensionVersion: 0x\(String(format: "%04X", version))")
        return version
    }
    
    /// PHASE 1: Disconnect from device
    func disconnectFromDevice(sessionId: String) async throws {
        print("PHASE 1: Disconnecting from device...")
        
        guard let session = currentSession else {
            throw SonyPTPError.sessionNotFound
        }
        
        // Close session
        try await session.close()
        currentSession = nil
        
        print("PHASE 1: Successfully disconnected")
    }
    
    /// Get session by ID
    func getSession(sessionId: String) -> SonyPTPSession? {
        if let session = currentSession {
            if session.sessionId == sessionId || session.deviceName == sessionId {
                return session
            }
        }
        return nil
    }
}

// MARK: - ICDeviceBrowserDelegate

extension SonyPTPManager {
    /// Handle device browser updates
    func deviceBrowser(_ browser: ICDeviceBrowser, didAdd device: ICDevice, moreComing: Bool) {
        print("PHASE 1: Device added: \(device.name ?? "Unknown")")
        
        if isSonyCamera(device) {
            discoveredDevices.append(device)
            print("PHASE 1: Sony camera detected: \(device.name ?? "Unknown")")
        }
    }
    
    func deviceBrowser(_ browser: ICDeviceBrowser, didRemove device: ICDevice, moreGoing: Bool) {
        print("PHASE 1: Device removed: \(device.name ?? "Unknown")")
        
        discoveredDevices.removeAll { $0.name == device.name }
    }
    
    func deviceBrowser(_ browser: ICDeviceBrowser, deviceDidChangeName device: ICDevice) {
        print("PHASE 1: Device name changed: \(device.name ?? "Unknown")")
    }
    
    func deviceBrowser(_ browser: ICDeviceBrowser, deviceDidChangeSharingState device: ICDevice) {
        print("PHASE 1: Device sharing state changed: \(device.name ?? "Unknown")")
    }
    
    func deviceBrowser(_ browser: ICDeviceBrowser, requestsSelect device: ICDevice) {
        print("PHASE 1: Device requests selection: \(device.name ?? "Unknown")")
    }
    
    func deviceBrowser(_ browser: ICDeviceBrowser, didEncounterError error: Error) {
        print("PHASE 1: Device browser error: \(error)")
    }
}

// MARK: - Supporting Types
struct SonyPtpDevice {
    let id: String
    let name: String
    let connectionType: ConnectionType
    let ipAddress: String?
    let port: Int?
    let manufacturer: String
    let model: String
    let capabilities: [String]
    
    enum ConnectionType: String {
        case usb = "usb"
        case wifi = "wifi"
    }
}

// MARK: - Errors
enum SonyPTPError: Error, LocalizedError {
    case deviceNotFound
    case sessionNotFound
    case handshakeFailed(String)
    case connectionFailed(String)
    
    var errorDescription: String? {
        switch self {
        case .deviceNotFound:
            return "Sony PTP device not found"
        case .sessionNotFound:
            return "Sony PTP session not found"
        case .handshakeFailed(let reason):
            return "Sony PTP handshake failed: \(reason)"
        case .connectionFailed(let reason):
            return "Sony connection failed: \(reason)"
        }
    }
}
