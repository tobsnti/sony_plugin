/// CameraLink-Core Plugin - Professional Camera Control API
/// 
/// This is the main entry point for the CameraLink-Core plugin, providing
/// a clean, expressive API that completely abstracts the complexity of
/// the PTP protocol from Flutter developers.
/// 
/// The API follows the strategic design principles:
/// - Simple, logical, and expressive (e.g., camera.connect(), camera.getLiveViewStream())
/// - Fully asynchronous operations
/// - Reactive state management through streams
/// - Complete PTP abstraction

import 'dart:async';
import 'dart:typed_data';

import 'src/api_bridge.dart';
import 'src/camera_device.dart';
import 'src/camera_session.dart';
import 'src/camera_state.dart';
import 'src/exceptions.dart';
import 'src/live_view_stream.dart';
import 'src/native_integration.dart';
import 'src/performance_optimizer.dart';
import 'src/error_recovery_manager.dart';
import 'src/live_camera_validator.dart';
import 'src/validation_types.dart';

/// Main CameraLink-Core plugin class providing professional camera control capabilities.
/// 
/// This class serves as the primary interface for Flutter developers to interact
/// with cameras via the Picture Transfer Protocol (PTP). It completely abstracts
/// the complexity of PTP communication and provides a clean, intuitive API.
/// 
/// Example usage:
/// ```dart
/// final camera = CameraLinkCore();
/// 
/// // Connect to a camera
/// await camera.connect();
/// 
/// // Get live view stream
/// final stream = camera.getLiveViewStream();
/// stream.listen((frame) {
///   // Handle live view frame
/// });
/// 
/// // Capture an image
/// final image = await camera.capture();
/// 
/// // Monitor camera state
/// camera.stateStream.listen((state) {
///   print('Camera state: $state');
/// });
/// ```
class CameraLinkCore {
  final CameraLinkCoreBridge _bridge = NativeIntegration();
  CameraSession? _session;
  final StreamController<CameraState> _stateController = StreamController<CameraState>.broadcast();
  final StreamController<CameraException> _errorController = StreamController<CameraException>.broadcast();
  
  // Phase 3: Performance and Error Recovery
  PerformanceOptimizer? _performanceOptimizer;
  ErrorRecoveryManager? _errorRecoveryManager;
  LiveCameraValidator? _cameraValidator;
  
  /// Stream of camera state changes.
  /// 
  /// Provides real-time updates about the camera's connection status,
  /// operational state, and any state transitions.
  Stream<CameraState> get stateStream => _stateController.stream;
  
  /// Stream of camera errors.
  /// 
  /// Provides detailed error information when camera operations fail,
  /// including connection issues, protocol errors, and hardware problems.
  Stream<CameraException> get errorStream => _errorController.stream;
  
  /// Current camera state.
  /// 
  /// Returns the current state of the camera connection and operations.
  CameraState get currentState => _session?.currentState ?? CameraState.disconnected;
  
  /// Whether the camera is currently connected.
  /// 
  /// Returns true if the camera is connected and ready for operations.
  bool get isConnected => _session?.isConnected ?? false;
  
  /// Whether live view is currently active.
  /// 
  /// Returns true if live view streaming is currently running.
  bool get isLiveViewActive => _session?.isLiveViewActive ?? false;
  
  /// Available camera devices.
  /// 
  /// Returns a list of all available camera devices that can be connected to.
  Future<List<CameraDevice>> getAvailableDevices() async {
    try {
      await _bridge.initialize();
      return await _bridge.getAvailableDevices();
    } catch (e) {
      _handleError(CameraException.fromError(e));
      rethrow;
    }
  }
  
  /// Initialize the camera system
  Future<void> initialize() async {
    try {
      await _bridge.initialize();
      
      // Initialize Phase 3 components
      await _initializePhase3Components();
      
    } catch (e) {
      _handleError(CameraException.fromError(e));
      rethrow;
    }
  }
  
  /// Initialize Phase 3 components
  Future<void> _initializePhase3Components() async {
    // Initialize performance optimizer
    _performanceOptimizer = PerformanceOptimizer();
    await _performanceOptimizer!.initialize();
    
    // Initialize error recovery manager
    _errorRecoveryManager = ErrorRecoveryManager(
      reconnectCallback: () async {
        if (_session?.device != null) {
          await connect(_session!.device);
        }
      },
      stateUpdateCallback: _updateState,
      errorCallback: _handleError,
    );
    await _errorRecoveryManager!.initialize();
    
    // Initialize camera validator
    _cameraValidator = LiveCameraValidator(
      getDevicesCallback: getAvailableDevices,
      connectCallback: (device) => connect(device),
      disconnectCallback: disconnect,
      getLiveViewCallback: getLiveViewStream,
      captureCallback: () async {
        final capturedImage = await capture();
        return capturedImage.toMap();
      },
    );
  }
  
  /// Connect to a camera device.
  /// 
  /// Establishes a connection to the specified camera device using the PTP protocol.
  /// This method performs the complete PTP handshake sequence and validates the connection.
  /// 
  /// [device] - The camera device to connect to. If null, connects to the first available device.
  /// 
  /// Throws [CameraException] if connection fails.
  Future<void> connect([CameraDevice? device]) async {
    try {
      _updateState(CameraState.connecting);
      
      final deviceId = device?.id ?? '';
      await _bridge.connect(deviceId);
      
      _session = CameraSession(device ?? CameraDevice.defaultDevice());
      _updateState(CameraState.connected);
    } catch (e) {
      _updateState(CameraState.error);
      _handleError(CameraException.fromError(e));
      rethrow;
    }
  }
  
  /// Disconnect from the current camera.
  /// 
  /// Gracefully terminates the connection to the camera and cleans up resources.
  /// This method ensures proper session cleanup and resource management.
  Future<void> disconnect() async {
    try {
      _updateState(CameraState.disconnecting);
      
      await _bridge.disconnect();
      
      _session?.dispose();
      _session = null;
      _updateState(CameraState.disconnected);
    } catch (e) {
      _handleError(CameraException.fromError(e));
      rethrow;
    }
  }
  
  /// Get a live view stream from the camera.
  /// 
  /// Returns a stream of live view frames from the camera. The stream provides
  /// JPEG-encoded frames at approximately 30 FPS with minimal latency.
  /// 
  /// The live view stream automatically handles:
  /// - Frame rate optimization
  /// - Error recovery for skipped frames
  /// - Resource management
  /// - Automatic reconnection on connection loss
  /// 
  /// Returns a [LiveViewStream] that can be listened to for frame data.
  /// 
  /// Throws [CameraException] if live view cannot be started.
  LiveViewStream getLiveViewStream() {
    if (!isConnected) {
      throw CameraException(
        code: 'NOT_CONNECTED',
        message: 'Camera must be connected before starting live view',
      );
    }
    
    return LiveViewStream(_bridge.invokeMethod, _handleError);
  }
  
  /// Capture an image from the camera.
  /// 
  /// Triggers the camera's shutter and captures a high-resolution image.
  /// This method implements the complete S1/S2 shutter sequence and handles
  /// image transfer and storage.
  /// 
  /// The capture process includes:
  /// - Shutter half-press (S1)
  /// - Shutter full-press (S2)
  /// - Image capture and processing
  /// - Image transfer to device
  /// - Local storage
  /// 
  /// Returns a [CapturedImage] object containing the image data and metadata.
  /// 
  /// Throws [CameraException] if capture fails.
  Future<CapturedImage> capture() async {
    if (!isConnected) {
      throw CameraException(
        code: 'NOT_CONNECTED',
        message: 'Camera must be connected before capturing',
      );
    }
    
    try {
      _updateState(CameraState.capturing);
      
      final result = await _bridge.capture();
      final image = CapturedImage.fromMap(result);
      
      _updateState(CameraState.connected);
      return image;
    } catch (e) {
      _updateState(CameraState.error);
      _handleError(CameraException.fromError(e));
      rethrow;
    }
  }
  
  /// Get a camera setting value.
  /// 
  /// Retrieves the current value of a specific camera setting.
  /// 
  /// [propertyCode] - The PTP property code for the setting to retrieve.
  /// 
  /// Returns the current value of the setting.
  /// 
  /// Throws [CameraException] if the setting cannot be retrieved.
  Future<dynamic> getSetting(int propertyCode) async {
    if (!isConnected) {
      throw CameraException(
        code: 'NOT_CONNECTED',
        message: 'Camera must be connected to get settings',
      );
    }
    
    try {
      return await _bridge.getSetting(propertyCode);
    } catch (e) {
      _handleError(CameraException.fromError(e));
      rethrow;
    }
  }
  
  /// Set a camera setting value.
  /// 
  /// Updates the value of a specific camera setting.
  /// 
  /// [propertyCode] - The PTP property code for the setting to update.
  /// [value] - The new value for the setting.
  /// 
  /// Throws [CameraException] if the setting cannot be updated.
  Future<void> setSetting(int propertyCode, dynamic value) async {
    if (!isConnected) {
      throw CameraException(
        code: 'NOT_CONNECTED',
        message: 'Camera must be connected to set settings',
      );
    }
    
    try {
      await _bridge.setSetting(propertyCode, value);
    } catch (e) {
      _handleError(CameraException.fromError(e));
      rethrow;
    }
  }
  
  /// Dispose of the camera instance.
  /// 
  /// Cleans up all resources associated with this camera instance,
  /// including disconnecting from the camera and closing streams.
  Future<void> dispose() async {
    try {
      await disconnect();
      await _bridge.dispose();
      
      // Dispose Phase 3 components
      await _performanceOptimizer?.dispose();
      await _errorRecoveryManager?.dispose();
      await _cameraValidator?.dispose();
      
      await _stateController.close();
      await _errorController.close();
    } catch (e) {
      // Ignore errors during disposal
    }
  }
  
  // Phase 3: Advanced Features
  
  /// Get performance metrics.
  /// 
  /// Returns detailed performance metrics including frame rate, memory usage,
  /// and other performance indicators.
  dynamic get performanceMetrics => _performanceOptimizer?.metrics;
  
  /// Get error recovery status.
  /// 
  /// Returns the current status of the error recovery system including
  /// recovery attempts, success rates, and error history.
  dynamic get recoveryStatus => _errorRecoveryManager?.status;
  
  /// Run comprehensive camera validation.
  /// 
  /// Performs a complete validation of the camera system including connection
  /// tests, performance tests, and stability tests.
  /// 
  /// Returns a detailed validation report with test results and recommendations.
  Future<ValidationReport> runValidation() async {
    if (_cameraValidator == null) {
      throw CameraException.validationError('Camera validator not initialized');
    }
    
    return await _cameraValidator!.runValidation();
  }
  
  /// Force error recovery.
  /// 
  /// Manually triggers the error recovery system to attempt reconnection
  /// and restore camera functionality.
  Future<void> forceRecovery() async {
    if (_errorRecoveryManager == null) {
      throw CameraException.validationError('Error recovery manager not initialized');
    }
    
    await _errorRecoveryManager!.forceReconnection();
  }
  
  /// Get performance optimizer.
  /// 
  /// Returns the performance optimizer instance for advanced performance tuning.
  PerformanceOptimizer? get performanceOptimizer => _performanceOptimizer;
  
  /// Get error recovery manager.
  /// 
  /// Returns the error recovery manager instance for advanced error handling.
  ErrorRecoveryManager? get errorRecoveryManager => _errorRecoveryManager;
  
  // Private methods for internal communication
  
  void _updateState(CameraState state) {
    _stateController.add(state);
  }
  
  void _handleError(CameraException error) {
    _errorController.add(error);
  }
}

/// Captured image data and metadata
class CapturedImage {
  final Uint8List data;
  final String format;
  final int width;
  final int height;
  final int fileSize;
  final DateTime timestamp;
  final Map<String, dynamic> metadata;
  
  const CapturedImage({
    required this.data,
    required this.format,
    required this.width,
    required this.height,
    required this.fileSize,
    required this.timestamp,
    this.metadata = const {},
  });
  
  /// Create from map
  factory CapturedImage.fromMap(Map<String, dynamic> map) {
    return CapturedImage(
      data: Uint8List.fromList((map['data'] as List<dynamic>).cast<int>()),
      format: map['format'] ?? 'JPEG',
      width: map['width'] ?? 0,
      height: map['height'] ?? 0,
      fileSize: map['fileSize'] ?? 0,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] ?? DateTime.now().millisecondsSinceEpoch),
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
    );
  }
  
  /// Convert to map
  Map<String, dynamic> toMap() {
    return {
      'data': data.toList(),
      'format': format,
      'width': width,
      'height': height,
      'fileSize': fileSize,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'metadata': metadata,
    };
  }
}
