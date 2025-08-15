/// Represents errors that can occur during camera operations.
/// 
/// This class provides a comprehensive error handling system for camera operations,
/// including PTP protocol errors, connection issues, and hardware problems.
/// It categorizes errors by type and provides detailed error information.
class CameraException implements Exception {
  /// The error code that identifies the specific type of error.
  final String code;
  
  /// A human-readable error message describing what went wrong.
  final String message;
  
  /// Additional details about the error, if available.
  final String? details;
  
  /// The underlying error that caused this exception, if any.
  final dynamic originalError;
  
  /// The timestamp when the error occurred.
  final DateTime timestamp;
  
  /// The stack trace at the time the error occurred.
  final StackTrace? stackTrace;
  
  /// The category of the error for easier handling.
  final CameraErrorCategory category;
  
  CameraException({
    required this.code,
    required this.message,
    this.details,
    this.originalError,
    DateTime? timestamp,
    this.stackTrace,
    this.category = CameraErrorCategory.unknown,
  }) : timestamp = timestamp ?? DateTime.now();
  
  /// Creates a CameraException from a generic error.
  /// 
  /// This factory method attempts to categorize and convert generic errors
  /// into specific CameraException instances.
  factory CameraException.fromError(dynamic error, [StackTrace? stackTrace]) {
    if (error is CameraException) {
      return error;
    }
    
    final errorString = error.toString().toLowerCase();
    
    // Categorize common error patterns
    if (errorString.contains('connection') || errorString.contains('connect')) {
      return CameraException(
        code: 'CONNECTION_ERROR',
        message: 'Failed to establish connection with camera',
        details: error.toString(),
        originalError: error,
        stackTrace: stackTrace,
        category: CameraErrorCategory.connection,
      );
    }
    
    if (errorString.contains('ptp') || errorString.contains('protocol')) {
      return CameraException(
        code: 'PTP_ERROR',
        message: 'PTP protocol communication error',
        details: error.toString(),
        originalError: error,
        stackTrace: stackTrace,
        category: CameraErrorCategory.protocol,
      );
    }
    
    if (errorString.contains('permission') || errorString.contains('access')) {
      return CameraException(
        code: 'PERMISSION_ERROR',
        message: 'Permission denied for camera access',
        details: error.toString(),
        originalError: error,
        stackTrace: stackTrace,
        category: CameraErrorCategory.permission,
      );
    }
    
    if (errorString.contains('timeout') || errorString.contains('timed out')) {
      return CameraException(
        code: 'TIMEOUT_ERROR',
        message: 'Operation timed out',
        details: error.toString(),
        originalError: error,
        stackTrace: stackTrace,
        category: CameraErrorCategory.timeout,
      );
    }
    
    if (errorString.contains('device') || errorString.contains('hardware')) {
      return CameraException(
        code: 'DEVICE_ERROR',
        message: 'Camera device error',
        details: error.toString(),
        originalError: error,
        stackTrace: stackTrace,
        category: CameraErrorCategory.device,
      );
    }
    
    // Default case
    return CameraException(
      code: 'UNKNOWN_ERROR',
      message: 'An unknown error occurred',
      details: error.toString(),
      originalError: error,
      stackTrace: stackTrace,
      category: CameraErrorCategory.unknown,
    );
  }
  
  /// Creates a connection error exception.
  factory CameraException.connectionError(String message, {String? details}) {
    return CameraException(
      code: 'CONNECTION_ERROR',
      message: message,
      details: details,
      category: CameraErrorCategory.connection,
    );
  }
  
  /// Creates a PTP protocol error exception.
  factory CameraException.ptpError(String message, {String? details}) {
    return CameraException(
      code: 'PTP_ERROR',
      message: message,
      details: details,
      category: CameraErrorCategory.protocol,
    );
  }
  
  /// Creates a permission error exception.
  factory CameraException.permissionError(String message, {String? details}) {
    return CameraException(
      code: 'PERMISSION_ERROR',
      message: message,
      details: details,
      category: CameraErrorCategory.permission,
    );
  }
  
  /// Creates a timeout error exception.
  factory CameraException.timeoutError(String message, {String? details}) {
    return CameraException(
      code: 'TIMEOUT_ERROR',
      message: message,
      details: details,
      category: CameraErrorCategory.timeout,
    );
  }
  
  /// Creates a device error exception.
  factory CameraException.deviceError(String message, {String? details}) {
    return CameraException(
      code: 'DEVICE_ERROR',
      message: message,
      details: details,
      category: CameraErrorCategory.device,
    );
  }
  
  /// Creates a not connected error exception.
  factory CameraException.notConnected() {
    return CameraException(
      code: 'NOT_CONNECTED',
      message: 'Camera is not connected',
      category: CameraErrorCategory.connection,
    );
  }
  
  /// Creates a live view error exception.
  factory CameraException.liveViewError(String message, {String? details}) {
    return CameraException(
      code: 'LIVE_VIEW_ERROR',
      message: message,
      details: details,
      category: CameraErrorCategory.liveView,
    );
  }
  
  /// Creates a capture error exception.
  factory CameraException.captureError(String message, {String? details}) {
    return CameraException(
      code: 'CAPTURE_ERROR',
      message: message,
      details: details,
      category: CameraErrorCategory.capture,
    );
  }
  
  /// Creates a settings error exception.
  factory CameraException.settingsError(String message, {String? details}) {
    return CameraException(
      code: 'SETTINGS_ERROR',
      message: message,
      details: details,
      category: CameraErrorCategory.settings,
    );
  }
  
  /// Creates a validation error exception.
  factory CameraException.validationError(String message, {String? details}) {
    return CameraException(
      code: 'VALIDATION_ERROR',
      message: message,
      details: details,
      category: CameraErrorCategory.unknown,
    );
  }
  
  /// Creates a performance error exception.
  factory CameraException.performanceError(String message, {String? details}) {
    return CameraException(
      code: 'PERFORMANCE_ERROR',
      message: message,
      details: details,
      category: CameraErrorCategory.unknown,
    );
  }
  
  /// Whether this error is recoverable.
  /// 
  /// Returns true if the error can be automatically recovered from,
  /// such as connection timeouts or temporary protocol errors.
  bool get isRecoverable {
    switch (category) {
      case CameraErrorCategory.connection:
      case CameraErrorCategory.timeout:
      case CameraErrorCategory.protocol:
        return true;
      case CameraErrorCategory.permission:
      case CameraErrorCategory.device:
      case CameraErrorCategory.liveView:
      case CameraErrorCategory.capture:
      case CameraErrorCategory.settings:
      case CameraErrorCategory.unknown:
        return false;
    }
  }
  
  /// Whether this error requires user intervention.
  /// 
  /// Returns true if the error requires user action to resolve,
  /// such as permission issues or hardware problems.
  bool get requiresUserIntervention {
    switch (category) {
      case CameraErrorCategory.permission:
      case CameraErrorCategory.device:
        return true;
      case CameraErrorCategory.connection:
      case CameraErrorCategory.timeout:
      case CameraErrorCategory.protocol:
      case CameraErrorCategory.liveView:
      case CameraErrorCategory.capture:
      case CameraErrorCategory.settings:
      case CameraErrorCategory.unknown:
        return false;
    }
  }
  
  /// A detailed error report for debugging purposes.
  String get errorReport {
    final buffer = StringBuffer();
    buffer.writeln('CameraException Report');
    buffer.writeln('====================');
    buffer.writeln('Code: $code');
    buffer.writeln('Message: $message');
    buffer.writeln('Category: ${category.name}');
    buffer.writeln('Timestamp: $timestamp');
    buffer.writeln('Recoverable: $isRecoverable');
    buffer.writeln('Requires User Intervention: $requiresUserIntervention');
    
    if (details != null) {
      buffer.writeln('Details: $details');
    }
    
    if (originalError != null) {
      buffer.writeln('Original Error: $originalError');
    }
    
    if (stackTrace != null) {
      buffer.writeln('Stack Trace:');
      buffer.writeln(stackTrace);
    }
    
    return buffer.toString();
  }
  
  @override
  String toString() {
    final buffer = StringBuffer();
    buffer.write('CameraException($code): $message');
    
    if (details != null) {
      buffer.write(' - $details');
    }
    
    return buffer.toString();
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CameraException &&
        other.code == code &&
        other.message == message &&
        other.category == category;
  }
  
  @override
  int get hashCode {
    return Object.hash(code, message, category);
  }
}

/// Categories of camera errors for easier handling and recovery.
enum CameraErrorCategory {
  /// Connection-related errors (USB, network, etc.)
  connection,
  
  /// PTP protocol communication errors
  protocol,
  
  /// Permission and access control errors
  permission,
  
  /// Timeout errors for operations
  timeout,
  
  /// Hardware and device errors
  device,
  
  /// Live view streaming errors
  liveView,
  
  /// Image capture errors
  capture,
  
  /// Camera settings errors
  settings,
  
  /// Unknown or uncategorized errors
  unknown,
}
