import Flutter
import Foundation

public class PtpCameraPlugin: NSObject, FlutterPlugin {
    private static let methodChannelName = "ptp_camera_plugin"
    
    private var methodChannel: FlutterMethodChannel?
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        print("PtpCameraPlugin: register called")
        
        let channel = FlutterMethodChannel(name: "ptp_camera_plugin", binaryMessenger: registrar.messenger())
        let instance = PtpCameraPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
        
        print("PtpCameraPlugin: Plugin registration completed successfully")
    }
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        print("PtpCameraPlugin: Method called: \(call.method)")
        
        switch call.method {
        case "initialize":
            initialize(result: result)
        case "getAvailableDevices":
            getAvailableDevices(result: result)
        case "connectToDevice":
            connect(call: call, result: result)
        case "checkLiveViewStatus":
            checkLiveViewStatus(result: result)
        case "startLiveView":
            startLiveView(result: result)
        case "captureImage":
            captureImage(result: result)
        case "disconnect":
            disconnect(result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    // MARK: - PHASE 1: Basic Methods
    
    private func initialize(result: @escaping FlutterResult) {
        print("PtpCameraPlugin: Initializing plugin...")
        
        Task {
            do {
                // Initialize the Sony PTP Manager
                let _ = SonyPTPManager.shared
                print("PtpCameraPlugin: Plugin initialized successfully")
                result(true)
            } catch {
                print("PtpCameraPlugin: Initialization failed: \(error)")
                result(FlutterError(code: "INITIALIZATION_FAILED", message: error.localizedDescription, details: nil))
            }
        }
    }
    
    private func getAvailableDevices(result: @escaping FlutterResult) {
        print("PtpCameraPlugin: Starting device discovery...")
        
        Task {
            do {
                let devices = try await SonyPTPManager.shared.discoverPTPDevices()
                print("PtpCameraPlugin: Discovered \(devices.count) devices")
                
                let deviceList = devices.map { device in
                    var deviceInfo: [String: Any] = [
                        "id": device.id,
                        "name": device.name,
                        "manufacturer": device.manufacturer,
                        "model": device.model,
                        "connectionType": device.connectionType.rawValue,
                        "capabilities": device.capabilities
                    ]
                    
                    // Handle optional values properly for Flutter
                    if let ipAddress = device.ipAddress {
                        deviceInfo["ipAddress"] = ipAddress
                    }
                    if let port = device.port {
                        deviceInfo["port"] = port
                    }
                    
                    print("PtpCameraPlugin: Device info: \(deviceInfo)")
                    return deviceInfo
                }
                
                print("PtpCameraPlugin: Returning \(deviceList.count) devices to Flutter")
                result(deviceList)
            } catch {
                print("PtpCameraPlugin: Device discovery failed: \(error)")
                result(FlutterError(code: "DEVICE_DISCOVERY_FAILED", message: error.localizedDescription, details: nil))
            }
        }
    }
    
    private func connect(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let deviceId = args["deviceId"] as? String else {
            print("PtpCameraPlugin: Invalid arguments for connect")
            result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing deviceId", details: nil))
            return
        }
        
        print("PtpCameraPlugin: Attempting to connect to device: \(deviceId)")
        
        Task {
            do {
                let session = try await SonyPTPManager.shared.connectToDevice(deviceId: deviceId)
                
                // Store session for Live View access
                SonyPTPManager.shared.currentSession = session
                
                // Return session info as a dictionary
                let sessionInfo: [String: Any] = [
                    "id": "session_\(deviceId)",
                    "deviceId": deviceId,
                    "connectionType": "usb"
                ]
                
                print("PtpCameraPlugin: Successfully connected to device: \(deviceId)")
                result(sessionInfo)
            } catch {
                print("PtpCameraPlugin: Connection failed: \(error)")
                result(FlutterError(code: "CONNECTION_FAILED", message: error.localizedDescription, details: nil))
            }
        }
    }
    
    private func checkLiveViewStatus(result: @escaping FlutterResult) {
        print("PtpCameraPlugin: Checking Live View status...")
        
        Task {
            do {
                guard let session = SonyPTPManager.shared.currentSession else {
                    throw NSError(domain: "PtpCameraPlugin", code: 1, userInfo: [NSLocalizedDescriptionKey: "No active session"])
                }
                
                let isEnabled = try await session.checkLiveViewStatus()
                print("PtpCameraPlugin: Live View status: \(isEnabled)")
                result(isEnabled)
            } catch {
                print("PtpCameraPlugin: Live View status check failed: \(error)")
                result(FlutterError(code: "LIVE_VIEW_STATUS_FAILED", message: error.localizedDescription, details: nil))
            }
        }
    }
    
    private func startLiveView(result: @escaping FlutterResult) {
        print("PtpCameraPlugin: Starting Live View...")
        
        Task {
            do {
                guard let session = SonyPTPManager.shared.currentSession else {
                    throw NSError(domain: "PtpCameraPlugin", code: 1, userInfo: [NSLocalizedDescriptionKey: "No active session"])
                }
                
                let stream = try await session.startLiveViewStream()
                print("PtpCameraPlugin: Live View stream started")
                
                // Start streaming frames
                Task {
                    for await frameData in stream {
                        // Send frame data to Flutter via event channel
                        print("PtpCameraPlugin: Sending Live View frame: \(frameData.count) bytes")
                        
                        // Send frame data to Flutter via method channel
                        DispatchQueue.main.async {
                            self.methodChannel?.invokeMethod("onLiveViewFrame", arguments: [
                                "frameData": frameData.base64EncodedString(),
                                "timestamp": Date().timeIntervalSince1970
                            ])
                        }
                    }
                }
                
                result(true)
            } catch {
                print("PtpCameraPlugin: Live View start failed: \(error)")
                result(FlutterError(code: "LIVE_VIEW_START_FAILED", message: error.localizedDescription, details: nil))
            }
        }
    }
    
    private func captureImage(result: @escaping FlutterResult) {
        print("PtpCameraPlugin: Capturing image...")
        
        Task {
            do {
                guard let session = SonyPTPManager.shared.currentSession else {
                    throw NSError(domain: "PtpCameraPlugin", code: 1, userInfo: [NSLocalizedDescriptionKey: "No active session"])
                }
                
                let success = try await session.captureImage()
                print("PtpCameraPlugin: Image capture: \(success ? "Success" : "Failed")")
                result(success)
            } catch {
                print("PtpCameraPlugin: Image capture failed: \(error)")
                result(FlutterError(code: "CAPTURE_FAILED", message: error.localizedDescription, details: nil))
            }
        }
    }
    
    private func disconnect(result: @escaping FlutterResult) {
        print("PtpCameraPlugin: Disconnecting from device...")
        
        Task {
            do {
                try await SonyPTPManager.shared.disconnectFromDevice(sessionId: "current")
                print("PtpCameraPlugin: Successfully disconnected from device")
                result(true)
            } catch {
                print("PtpCameraPlugin: Disconnection failed: \(error)")
                result(FlutterError(code: "DISCONNECTION_FAILED", message: error.localizedDescription, details: nil))
            }
        }
    }
    
    // MARK: - Event Channel Support (minimal for Phase 1)
    
    public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        print("PtpCameraPlugin: Event channel listener registered")
        return nil
    }
    
    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        print("PtpCameraPlugin: Event channel listener cancelled")
        return nil
    }
}

// MARK: - FlutterStreamHandler Extension
extension PtpCameraPlugin: FlutterStreamHandler {
}


