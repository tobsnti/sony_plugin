import 'dart:async';
import 'dart:typed_data';

import 'exceptions.dart';

/// Manages a live view stream from a camera.
/// 
/// This class provides a clean interface for receiving and processing
/// live view frames from the camera. It handles frame rate optimization,
/// error recovery, and resource management automatically.
class LiveViewStream {
  /// Function to invoke native methods for live view operations.
  final Future<dynamic> Function(String method, [Map<String, dynamic>? arguments]) _invokeMethod;
  
  /// Function to handle errors that occur during live view operations.
  final void Function(CameraException error) _handleError;
  
  /// Stream controller for live view frames.
  StreamController<LiveViewFrame>? _frameController;
  
  /// Stream controller for live view state changes.
  StreamController<LiveViewState>? _stateController;
  
  /// Whether the live view stream is currently active.
  bool _isActive;
  
  /// The current frame rate of the live view stream.
  double _currentFrameRate;
  
  /// The target frame rate for the live view stream.
  final double _targetFrameRate;
  
  /// Timer for frame rate monitoring.
  Timer? _frameRateTimer;
  
  /// Counter for frames received in the current monitoring period.
  int _frameCount;
  
  /// Timestamp of the last frame received.
  DateTime? _lastFrameTime;
  
  /// Whether the stream has been disposed.
  bool _isDisposed;
  
  LiveViewStream(
    this._invokeMethod,
    this._handleError, {
    double targetFrameRate = 30.0,
  })  : _isActive = false,
        _currentFrameRate = 0.0,
        _targetFrameRate = targetFrameRate,
        _frameCount = 0,
        _isDisposed = false;
  
  /// Stream of live view frames.
  /// 
  /// This stream provides JPEG-encoded frames from the camera
  /// at approximately the target frame rate.
  Stream<LiveViewFrame> get frameStream {
    if (_frameController == null) {
      _frameController = StreamController<LiveViewFrame>.broadcast();
    }
    return _frameController!.stream;
  }
  
  /// Stream of live view state changes.
  /// 
  /// This stream provides updates about the live view stream state,
  /// including start, stop, and error conditions.
  Stream<LiveViewState> get stateStream {
    if (_stateController == null) {
      _stateController = StreamController<LiveViewState>.broadcast();
    }
    return _stateController!.stream;
  }
  
  /// Whether the live view stream is currently active.
  bool get isActive => _isActive;
  
  /// The current frame rate of the live view stream.
  double get currentFrameRate => _currentFrameRate;
  
  /// The target frame rate for the live view stream.
  double get targetFrameRate => _targetFrameRate;
  
  /// The number of frames received in the current monitoring period.
  int get frameCount => _frameCount;
  
  /// Start live view streaming.
  /// 
  /// Begins streaming live view frames from the camera. The stream will
  /// provide JPEG-encoded frames at approximately 30 FPS with minimal latency.
  /// 
  /// Throws [CameraException] if live view cannot be started.
  Future<void> start() async {
    if (_isActive) {
      throw CameraException.liveViewError('Live view is already active');
    }
    
    try {
      _updateState(LiveViewState.starting);
      
      // Start live view on native side
      await _invokeMethod('startLiveView');
      
      _isActive = true;
      _lastFrameTime = DateTime.now();
      _frameCount = 0;
      
      _updateState(LiveViewState.active);
      
      // Start frame processing
      _startFrameRateMonitoring();
      
    } catch (e) {
      _updateState(LiveViewState.error);
      _handleError(CameraException.fromError(e));
      rethrow;
    }
  }
  
  /// Stop live view streaming.
  /// 
  /// Stops the live view stream and cleans up resources.
  /// 
  /// Throws [CameraException] if live view cannot be stopped.
  Future<void> stop() async {
    if (!_isActive) {
      return; // Already stopped
    }
    
    try {
      _updateState(LiveViewState.stopping);
      
      // Stop frame processing
      _stopFrameRateMonitoring();
      
      // Stop live view on native side
      await _invokeMethod('stopLiveView');
      
      _isActive = false;
      _currentFrameRate = 0.0;
      
      _updateState(LiveViewState.stopped);
      
    } catch (e) {
      _handleError(CameraException.fromError(e));
      rethrow;
    }
  }
  
  /// Disposes of the live view stream and cleans up resources.
  /// 
  /// This method should be called when the live view stream is no longer needed
  /// to ensure proper cleanup and resource management.
  Future<void> dispose() async {
    if (_isDisposed) return;
    
    await stop();
    
    await _frameController?.close();
    await _stateController?.close();
    
    _frameController = null;
    _stateController = null;
    _isDisposed = true;
  }
  
  /// Adds a frame to the live view stream.
  /// 
  /// This method is called internally by the native layer to add
  /// new frames to the stream. It handles frame rate tracking and
  /// error recovery automatically.
  void addFrame(LiveViewFrame frame) {
    if (_isDisposed || !_isActive) return;
    
    try {
      _frameCount++;
      _lastFrameTime = DateTime.now();
      
      _frameController?.add(frame);
    } catch (e) {
      _handleError(CameraException.fromError(e));
    }
  }
  
  /// Updates the live view state.
  void _updateState(LiveViewState state) {
    if (_isDisposed) return;
    _stateController?.add(state);
  }
  
  /// Starts frame rate monitoring.
  void _startFrameRateMonitoring() {
    _frameRateTimer?.cancel();
    _frameRateTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateFrameRate();
    });
  }
  
  /// Stops frame rate monitoring.
  void _stopFrameRateMonitoring() {
    _frameRateTimer?.cancel();
    _frameRateTimer = null;
  }
  
  /// Updates the current frame rate based on received frames.
  void _updateFrameRate() {
    if (_lastFrameTime == null) {
      _currentFrameRate = 0.0;
      return;
    }
    
    final now = DateTime.now();
    final timeDiff = now.difference(_lastFrameTime!).inMilliseconds;
    
    if (timeDiff > 0) {
      _currentFrameRate = (_frameCount * 1000) / timeDiff;
    }
    
    // Reset frame count for next monitoring period
    _frameCount = 0;
    _lastFrameTime = now;
    
    // Warn if frame rate is too low
    if (_currentFrameRate < _targetFrameRate * 0.8) {
      _handleError(CameraException.liveViewError(
        'Live view frame rate is below target',
        details: 'Current: ${_currentFrameRate.toStringAsFixed(1)} FPS, Target: $_targetFrameRate FPS',
      ));
    }
  }
}

/// Represents a live view frame from the camera.
/// 
/// This class encapsulates the data and metadata for a single
/// live view frame received from the camera.
class LiveViewFrame {
  /// The frame data as JPEG bytes.
  final Uint8List data;
  
  /// The timestamp when the frame was captured.
  final DateTime timestamp;
  
  /// The frame width in pixels.
  final int width;
  
  /// The frame height in pixels.
  final int height;
  
  /// The frame format (typically 'JPEG').
  final String format;
  
  /// Additional frame metadata.
  final Map<String, dynamic> metadata;
  
  const LiveViewFrame({
    required this.data,
    required this.timestamp,
    required this.width,
    required this.height,
    this.format = 'JPEG',
    this.metadata = const {},
  });
  
  /// Creates a LiveViewFrame from a map representation.
  factory LiveViewFrame.fromMap(Map<String, dynamic> map) {
    return LiveViewFrame(
      data: Uint8List.fromList(List<int>.from(map['data'] ?? [])),
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] ?? 0),
      width: map['width'] ?? 0,
      height: map['height'] ?? 0,
      format: map['format'] ?? 'JPEG',
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
    );
  }
  
  /// Converts the frame to a map representation.
  Map<String, dynamic> toMap() {
    return {
      'data': data.toList(),
      'timestamp': timestamp.millisecondsSinceEpoch,
      'width': width,
      'height': height,
      'format': format,
      'metadata': metadata,
    };
  }
  
  /// The frame size in bytes.
  int get size => data.length;
  
  /// The aspect ratio of the frame.
  double get aspectRatio => width > 0 ? width / height : 1.0;
  
  /// Whether the frame is valid (has data and dimensions).
  bool get isValid => data.isNotEmpty && width > 0 && height > 0;
  
  /// Creates a copy of this frame with the given fields replaced by new values.
  LiveViewFrame copyWith({
    Uint8List? data,
    DateTime? timestamp,
    int? width,
    int? height,
    String? format,
    Map<String, dynamic>? metadata,
    bool? skipped,
  }) {
    return LiveViewFrame(
      data: data ?? this.data,
      timestamp: timestamp ?? this.timestamp,
      width: width ?? this.width,
      height: height ?? this.height,
      format: format ?? this.format,
      metadata: metadata ?? this.metadata,
    );
  }
}

/// Represents the state of a live view stream.
enum LiveViewState {
  /// Live view is being started.
  starting,
  
  /// Live view is active and providing frames.
  active,
  
  /// Live view is being stopped.
  stopping,
  
  /// Live view is stopped.
  stopped,
  
  /// Live view encountered an error.
  error,
}
