import 'camera_device.dart';
import 'camera_state.dart';

/// Manages the session state and lifecycle of a camera connection.
/// 
/// This class handles the internal state management of a camera session,
/// including connection status, live view state, and session metadata.
/// It provides a clean interface for tracking the camera's operational state.
class CameraSession {
  /// The camera device associated with this session.
  final CameraDevice device;
  
  /// The current state of the camera session.
  CameraState _currentState;
  
  /// Whether live view is currently active.
  bool _isLiveViewActive;
  
  /// Timestamp when the session was created.
  final DateTime createdAt;
  
  /// Timestamp when the session was last active.
  DateTime _lastActive;
  
  /// Number of successful operations performed in this session.
  int _operationCount;
  
  /// Number of errors encountered in this session.
  int _errorCount;
  
  /// Session metadata and configuration.
  final Map<String, dynamic> _metadata;
  
  /// Whether the session has been disposed.
  bool _isDisposed;
  
  /// Create a new camera session with the specified device.
  /// 
  /// [device] - The camera device for this session.
  CameraSession(this.device)
      : _currentState = CameraState.disconnected,
        _isLiveViewActive = false,
        createdAt = DateTime.now(),
        _lastActive = DateTime.now(),
        _operationCount = 0,
        _errorCount = 0,
        _metadata = {},
        _isDisposed = false;
  
  /// The current state of the camera session.
  CameraState get currentState => _currentState;
  
  /// Whether the camera is currently connected.
  bool get isConnected => _currentState == CameraState.connected;
  
  /// Whether live view is currently active.
  bool get isLiveViewActive => _isLiveViewActive;
  
  /// Whether the session has been disposed.
  bool get isDisposed => _isDisposed;
  
  /// The duration of the current session.
  Duration get sessionDuration => DateTime.now().difference(createdAt);
  
  /// The time since the session was last active.
  Duration get timeSinceLastActive => DateTime.now().difference(_lastActive);
  
  /// The number of successful operations performed in this session.
  int get operationCount => _operationCount;
  
  /// The number of errors encountered in this session.
  int get errorCount => _errorCount;
  
  /// The success rate of operations in this session.
  double get successRate {
    final total = _operationCount + _errorCount;
    return total > 0 ? _operationCount / total : 1.0;
  }
  
  /// Session metadata and configuration.
  Map<String, dynamic> get metadata => Map.unmodifiable(_metadata);
  
  /// Updates the current state of the session.
  /// 
  /// This method should be called whenever the camera's state changes
  /// to maintain accurate session tracking.
  void updateState(CameraState newState) {
    if (_isDisposed) return;
    
    _currentState = newState;
    _lastActive = DateTime.now();
    
    // Track operations based on state changes
    if (newState == CameraState.connected) {
      _operationCount++;
    } else if (newState == CameraState.error) {
      _errorCount++;
    }
  }
  
  /// Updates the live view state.
  /// 
  /// This method should be called when live view is started or stopped.
  void updateLiveViewState(bool isActive) {
    if (_isDisposed) return;
    
    _isLiveViewActive = isActive;
    _lastActive = DateTime.now();
    
    if (isActive) {
      _operationCount++;
    }
  }
  
  /// Records a successful operation.
  /// 
  /// This method should be called when operations like capture,
  /// settings changes, or other camera operations succeed.
  void recordSuccessfulOperation() {
    if (_isDisposed) return;
    
    _operationCount++;
    _lastActive = DateTime.now();
  }
  
  /// Records an error occurrence.
  /// 
  /// This method should be called when operations fail or errors occur.
  void recordError() {
    if (_isDisposed) return;
    
    _errorCount++;
    _lastActive = DateTime.now();
  }
  
  /// Sets a metadata value for the session.
  /// 
  /// This method allows storing session-specific configuration
  /// and metadata that can be used throughout the session lifecycle.
  void setMetadata(String key, dynamic value) {
    if (_isDisposed) return;
    
    _metadata[key] = value;
  }
  
  /// Gets a metadata value from the session.
  /// 
  /// This method retrieves session-specific configuration
  /// and metadata that was previously stored.
  dynamic getMetadata(String key) {
    return _metadata[key];
  }
  
  /// Checks if the session is still valid and active.
  /// 
  /// Returns true if the session is not disposed and the camera
  /// is in a valid operational state.
  bool get isValid {
    if (_isDisposed) return false;
    
    // Check if the session has been inactive for too long
    final maxInactiveDuration = Duration(hours: 24);
    if (timeSinceLastActive > maxInactiveDuration) {
      return false;
    }
    
    return true;
  }
  
  /// Gets a summary of the session statistics.
  /// 
  /// Returns a map containing key session metrics and statistics
  /// that can be used for monitoring and debugging.
  Map<String, dynamic> get sessionSummary {
    return {
      'device': device.toMap(),
      'currentState': _currentState.name,
      'isLiveViewActive': _isLiveViewActive,
      'isConnected': isConnected,
      'sessionDuration': sessionDuration.inSeconds,
      'timeSinceLastActive': timeSinceLastActive.inSeconds,
      'operationCount': _operationCount,
      'errorCount': _errorCount,
      'successRate': successRate,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'lastActive': _lastActive.millisecondsSinceEpoch,
      'isValid': isValid,
      'metadata': Map.unmodifiable(_metadata),
    };
  }
  
  /// Creates a copy of this session with updated properties.
  /// 
  /// This method allows creating a new session instance with modified
  /// properties while preserving the original object's immutability.
  CameraSession copyWith({
    CameraDevice? device,
    CameraState? currentState,
    bool? isLiveViewActive,
    int? operationCount,
    int? errorCount,
    Map<String, dynamic>? metadata,
  }) {
    final session = CameraSession(device ?? this.device);
    session._currentState = currentState ?? _currentState;
    session._isLiveViewActive = isLiveViewActive ?? _isLiveViewActive;
    session._operationCount = operationCount ?? _operationCount;
    session._errorCount = errorCount ?? _errorCount;
    
    if (metadata != null) {
      session._metadata.addAll(metadata);
    }
    
    return session;
  }
  
  /// Disposes of the session and cleans up resources.
  /// 
  /// This method should be called when the session is no longer needed
  /// to ensure proper cleanup and resource management.
  void dispose() {
    if (_isDisposed) return;
    
    _isDisposed = true;
    _currentState = CameraState.disconnected;
    _isLiveViewActive = false;
    _metadata.clear();
  }
  
  @override
  String toString() {
    return 'CameraSession(${device.displayName}, state: ${_currentState.name}, '
           'liveView: $_isLiveViewActive, operations: $_operationCount, '
           'errors: $_errorCount)';
  }
}
