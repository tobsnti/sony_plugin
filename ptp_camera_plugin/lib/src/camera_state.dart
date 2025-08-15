/// Represents the current state of a camera connection and operations.
/// 
/// This enum provides a comprehensive set of states that a camera can be in,
/// allowing for reactive state management and proper error handling.
enum CameraState {
  /// Camera is not connected and no connection attempt is in progress.
  disconnected,
  
  /// Camera connection is being established.
  /// This includes the PTP handshake sequence and device validation.
  connecting,
  
  /// Camera is successfully connected and ready for operations.
  /// All PTP handshake steps have been completed successfully.
  connected,
  
  /// Camera connection is being terminated.
  /// This includes proper session cleanup and resource management.
  disconnecting,
  
  /// Live view streaming is being started.
  /// This includes enabling live view and establishing the frame stream.
  startingLiveView,
  
  /// Live view streaming is active and providing frames.
  /// The camera is continuously sending live view frames.
  liveViewActive,
  
  /// Live view streaming is being stopped.
  /// This includes disabling live view and cleaning up the stream.
  stoppingLiveView,
  
  /// Camera is capturing an image.
  /// This includes the S1/S2 shutter sequence and image processing.
  capturing,
  
  /// Camera is transferring a captured image.
  /// This includes downloading the image data from the camera.
  transferring,
  
  /// Camera is in an error state.
  /// This indicates a problem with the connection or operation.
  error,
  
  /// Camera is attempting to reconnect after a connection loss.
  /// This includes automatic reconnection with exponential backoff.
  reconnecting,
  
  /// Camera is in a maintenance or calibration state.
  /// This is typically used during firmware updates or calibration.
  maintenance,
}

/// Extension methods for CameraState to provide additional functionality.
extension CameraStateExtension on CameraState {
  /// Whether the camera is in a connected state.
  /// 
  /// Returns true if the camera is connected and ready for operations.
  bool get isConnected => this == CameraState.connected;
  
  /// Whether the camera is in a connecting state.
  /// 
  /// Returns true if the camera is currently attempting to connect.
  bool get isConnecting => this == CameraState.connecting;
  
  /// Whether the camera is in a disconnected state.
  /// 
  /// Returns true if the camera is not connected.
  bool get isDisconnected => this == CameraState.disconnected;
  
  /// Whether the camera is in an error state.
  /// 
  /// Returns true if the camera is in an error condition.
  bool get isError => this == CameraState.error;
  
  /// Whether the camera is in a live view state.
  /// 
  /// Returns true if live view is active or being started/stopped.
  bool get isLiveViewState => this == CameraState.startingLiveView ||
                              this == CameraState.liveViewActive ||
                              this == CameraState.stoppingLiveView;
  
  /// Whether the camera is in a capture state.
  /// 
  /// Returns true if the camera is capturing or transferring an image.
  bool get isCaptureState => this == CameraState.capturing ||
                             this == CameraState.transferring;
  
  /// Whether the camera is in a transitional state.
  /// 
  /// Returns true if the camera is in a state that indicates an operation is in progress.
  bool get isTransitional => this == CameraState.connecting ||
                             this == CameraState.disconnecting ||
                             this == CameraState.startingLiveView ||
                             this == CameraState.stoppingLiveView ||
                             this == CameraState.capturing ||
                             this == CameraState.transferring ||
                             this == CameraState.reconnecting;
  
  /// A human-readable description of the camera state.
  String get description {
    switch (this) {
      case CameraState.disconnected:
        return 'Disconnected';
      case CameraState.connecting:
        return 'Connecting';
      case CameraState.connected:
        return 'Connected';
      case CameraState.disconnecting:
        return 'Disconnecting';
      case CameraState.startingLiveView:
        return 'Starting Live View';
      case CameraState.liveViewActive:
        return 'Live View Active';
      case CameraState.stoppingLiveView:
        return 'Stopping Live View';
      case CameraState.capturing:
        return 'Capturing';
      case CameraState.transferring:
        return 'Transferring';
      case CameraState.error:
        return 'Error';
      case CameraState.reconnecting:
        return 'Reconnecting';
      case CameraState.maintenance:
        return 'Maintenance';
    }
  }
  
  /// Whether operations can be performed in this state.
  /// 
  /// Returns true if the camera is in a state where operations like
  /// capture, live view, or settings changes can be performed.
  bool get canPerformOperations => this == CameraState.connected ||
                                   this == CameraState.liveViewActive;
  
  /// Whether the camera can be connected in this state.
  /// 
  /// Returns true if the camera is in a state where a connection attempt can be made.
  bool get canConnect => this == CameraState.disconnected ||
                         this == CameraState.error;
  
  /// Whether the camera can be disconnected in this state.
  /// 
  /// Returns true if the camera is in a state where it can be disconnected.
  bool get canDisconnect => this == CameraState.connected ||
                            this == CameraState.liveViewActive ||
                            this == CameraState.error;
}
