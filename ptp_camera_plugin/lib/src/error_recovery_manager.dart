import 'dart:async';

import 'camera_state.dart';
import 'exceptions.dart';

/// Error Recovery Manager for CameraLink-Core
/// 
/// This class provides advanced error recovery capabilities including automatic
/// reconnection, graceful degradation, and intelligent error handling strategies.
class ErrorRecoveryManager {
  /// Recovery configuration
  final RecoveryConfig config;
  
  /// Recovery state
  bool _isRecovering = false;
  bool _isDisposed = false;
  int _recoveryAttempts = 0;
  DateTime? _lastRecoveryAttempt;
  DateTime? _lastSuccessfulConnection;
  
  /// Error tracking
  final List<CameraException> _recentErrors = [];
  final List<String> _recoveryLog = [];
  
  /// Recovery timers
  Timer? _recoveryTimer;
  Timer? _healthCheckTimer;
  
  /// Callbacks
  final Future<void> Function() _reconnectCallback;
  final void Function(CameraState) _stateUpdateCallback;
  final void Function(CameraException) _errorCallback;
  
  ErrorRecoveryManager({
    required Future<void> Function() reconnectCallback,
    required void Function(CameraState) stateUpdateCallback,
    required void Function(CameraException) errorCallback,
    RecoveryConfig? config,
  }) : _reconnectCallback = reconnectCallback,
       _stateUpdateCallback = stateUpdateCallback,
       _errorCallback = errorCallback,
       config = config ?? RecoveryConfig.defaultConfig();
  
  /// Initialize the error recovery manager
  Future<void> initialize() async {
    if (_isDisposed) return;
    
    try {
      // Start health check monitoring
      _startHealthCheck();
      
      _addRecoveryLog('Error recovery manager initialized');
    } catch (e) {
      throw CameraException.connectionError(
        'Failed to initialize error recovery manager',
        details: e.toString(),
      );
    }
  }
  
  /// Handle camera error
  Future<void> handleError(CameraException error) async {
    if (_isDisposed) return;
    
    // Track the error
    _addError(error);
    
    // Determine recovery strategy
    final strategy = _determineRecoveryStrategy(error);
    
    _addRecoveryLog('Error detected: ${error.message} - Strategy: $strategy');
    
    switch (strategy) {
      case RecoveryStrategy.immediate:
        await _handleImmediateRecovery(error);
        break;
      case RecoveryStrategy.delayed:
        await _handleDelayedRecovery(error);
        break;
      case RecoveryStrategy.manual:
        await _handleManualRecovery(error);
        break;
      case RecoveryStrategy.none:
        await _handleNoRecovery(error);
        break;
    }
  }
  
  /// Determine recovery strategy based on error
  RecoveryStrategy _determineRecoveryStrategy(CameraException error) {
    // Check if we should attempt recovery
    if (_recoveryAttempts >= config.maxRecoveryAttempts) {
      return RecoveryStrategy.manual;
    }
    
    // Check error category
    switch (error.category) {
      case CameraErrorCategory.connection:
        return RecoveryStrategy.immediate;
      case CameraErrorCategory.timeout:
        return RecoveryStrategy.delayed;
      case CameraErrorCategory.protocol:
        return RecoveryStrategy.delayed;
      case CameraErrorCategory.permission:
        return RecoveryStrategy.manual;
      case CameraErrorCategory.device:
        return RecoveryStrategy.delayed;
      case CameraErrorCategory.liveView:
        return RecoveryStrategy.delayed;
      case CameraErrorCategory.capture:
        return RecoveryStrategy.none;
      case CameraErrorCategory.settings:
        return RecoveryStrategy.none;
      case CameraErrorCategory.unknown:
        return RecoveryStrategy.delayed;
    }
  }
  
  /// Handle immediate recovery
  Future<void> _handleImmediateRecovery(CameraException error) async {
    if (_isRecovering) return;
    
    _isRecovering = true;
    _stateUpdateCallback(CameraState.reconnecting);
    
    _addRecoveryLog('Starting immediate recovery...');
    
    try {
      await _attemptReconnection();
    } catch (e) {
      _addRecoveryLog('Immediate recovery failed: $e');
      _errorCallback(CameraException.fromError(e));
    } finally {
      _isRecovering = false;
    }
  }
  
  /// Handle delayed recovery
  Future<void> _handleDelayedRecovery(CameraException error) async {
    if (_isRecovering) return;
    
    final delay = _calculateRecoveryDelay();
    
    _addRecoveryLog('Scheduling delayed recovery in ${delay.inSeconds} seconds...');
    
    _recoveryTimer?.cancel();
    _recoveryTimer = Timer(delay, () async {
      await _handleImmediateRecovery(error);
    });
  }
  
  /// Handle manual recovery
  Future<void> _handleManualRecovery(CameraException error) async {
    _addRecoveryLog('Manual recovery required for: ${error.message}');
    _stateUpdateCallback(CameraState.error);
    _errorCallback(error);
  }
  
  /// Handle no recovery
  Future<void> _handleNoRecovery(CameraException error) async {
    _addRecoveryLog('No recovery attempted for: ${error.message}');
    _errorCallback(error);
  }
  
  /// Attempt reconnection
  Future<void> _attemptReconnection() async {
    _recoveryAttempts++;
    _lastRecoveryAttempt = DateTime.now();
    
    _addRecoveryLog('Reconnection attempt $_recoveryAttempts/${config.maxRecoveryAttempts}');
    
    try {
      await _reconnectCallback();
      
      // Reconnection successful
      _recoveryAttempts = 0;
      _lastSuccessfulConnection = DateTime.now();
      _stateUpdateCallback(CameraState.connected);
      
      _addRecoveryLog('Reconnection successful');
      
      // Clear recent errors after successful reconnection
      _recentErrors.clear();
      
    } catch (e) {
      _addRecoveryLog('Reconnection attempt failed: $e');
      
      if (_recoveryAttempts >= config.maxRecoveryAttempts) {
        _addRecoveryLog('Max recovery attempts reached');
        _stateUpdateCallback(CameraState.error);
        _errorCallback(CameraException.connectionError(
          'Failed to reconnect after $_recoveryAttempts attempts',
          details: e.toString(),
        ));
      }
    }
  }
  
  /// Calculate recovery delay with exponential backoff
  Duration _calculateRecoveryDelay() {
    final baseDelay = config.baseRecoveryDelay;
    final maxDelay = config.maxRecoveryDelay;
    final backoffMultiplier = config.backoffMultiplier;
    
    final delay = baseDelay * (backoffMultiplier * (_recoveryAttempts - 1));
    
    return delay > maxDelay ? maxDelay : delay;
  }
  
  /// Start health check monitoring
  void _startHealthCheck() {
    _healthCheckTimer = Timer.periodic(
      Duration(seconds: config.healthCheckInterval),
      (_) => _performHealthCheck(),
    );
  }
  
  /// Perform health check
  void _performHealthCheck() {
    if (_isDisposed) return;
    
    // Check if we need to reset recovery attempts
    if (_lastSuccessfulConnection != null) {
      final timeSinceLastSuccess = DateTime.now().difference(_lastSuccessfulConnection!);
      if (timeSinceLastSuccess > Duration(minutes: config.recoveryResetMinutes)) {
        _recoveryAttempts = 0;
        _addRecoveryLog('Recovery attempts reset due to successful connection');
      }
    }
    
    // Check for stale recovery attempts
    if (_lastRecoveryAttempt != null) {
      final timeSinceLastAttempt = DateTime.now().difference(_lastRecoveryAttempt!);
      if (timeSinceLastAttempt > Duration(minutes: config.staleRecoveryMinutes)) {
        _recoveryAttempts = 0;
        _addRecoveryLog('Recovery attempts reset due to stale recovery');
      }
    }
  }
  
  /// Add error to tracking
  void _addError(CameraException error) {
    _recentErrors.add(error);
    if (_recentErrors.length > config.maxErrorHistory) {
      _recentErrors.removeAt(0);
    }
  }
  
  /// Add recovery log entry
  void _addRecoveryLog(String message) {
    final timestamp = DateTime.now().toString().substring(11, 19);
    _recoveryLog.add('[$timestamp] $message');
    
    if (_recoveryLog.length > config.maxLogEntries) {
      _recoveryLog.removeAt(0);
    }
  }
  
  /// Get recovery status
  RecoveryStatus get status {
    return RecoveryStatus(
      isRecovering: _isRecovering,
      recoveryAttempts: _recoveryAttempts,
      maxRecoveryAttempts: config.maxRecoveryAttempts,
      lastRecoveryAttempt: _lastRecoveryAttempt,
      lastSuccessfulConnection: _lastSuccessfulConnection,
      recentErrors: List.unmodifiable(_recentErrors),
      recoveryLog: List.unmodifiable(_recoveryLog),
    );
  }
  
  /// Check if recovery is in progress
  bool get isRecovering => _isRecovering;
  
  /// Check if max recovery attempts reached
  bool get hasReachedMaxAttempts => _recoveryAttempts >= config.maxRecoveryAttempts;
  
  /// Get recovery attempts count
  int get recoveryAttempts => _recoveryAttempts;
  
  /// Reset recovery attempts
  void resetRecoveryAttempts() {
    _recoveryAttempts = 0;
    _addRecoveryLog('Recovery attempts manually reset');
  }
  
  /// Force reconnection attempt
  Future<void> forceReconnection() async {
    if (_isRecovering) return;
    
    _addRecoveryLog('Force reconnection requested');
    await _handleImmediateRecovery(
      CameraException.connectionError('Force reconnection'),
    );
  }
  
  /// Dispose the error recovery manager
  Future<void> dispose() async {
    if (_isDisposed) return;
    
    _isDisposed = true;
    
    _recoveryTimer?.cancel();
    _healthCheckTimer?.cancel();
    
    _recentErrors.clear();
    _recoveryLog.clear();
  }
}

/// Recovery configuration
class RecoveryConfig {
  final int maxRecoveryAttempts;
  final Duration baseRecoveryDelay;
  final Duration maxRecoveryDelay;
  final double backoffMultiplier;
  final int healthCheckInterval;
  final int recoveryResetMinutes;
  final int staleRecoveryMinutes;
  final int maxErrorHistory;
  final int maxLogEntries;
  
  const RecoveryConfig({
    this.maxRecoveryAttempts = 5,
    this.baseRecoveryDelay = const Duration(seconds: 2),
    this.maxRecoveryDelay = const Duration(minutes: 5),
    this.backoffMultiplier = 2.0,
    this.healthCheckInterval = 30, // seconds
    this.recoveryResetMinutes = 10,
    this.staleRecoveryMinutes = 5,
    this.maxErrorHistory = 20,
    this.maxLogEntries = 100,
  });
  
  factory RecoveryConfig.defaultConfig() {
    return const RecoveryConfig();
  }
  
  factory RecoveryConfig.aggressive() {
    return const RecoveryConfig(
      maxRecoveryAttempts: 10,
      baseRecoveryDelay: Duration(seconds: 1),
      maxRecoveryDelay: Duration(minutes: 2),
      backoffMultiplier: 1.5,
    );
  }
  
  factory RecoveryConfig.conservative() {
    return const RecoveryConfig(
      maxRecoveryAttempts: 3,
      baseRecoveryDelay: Duration(seconds: 5),
      maxRecoveryDelay: Duration(minutes: 10),
      backoffMultiplier: 3.0,
    );
  }
}

/// Recovery strategy
enum RecoveryStrategy {
  immediate,
  delayed,
  manual,
  none,
}

/// Recovery status
class RecoveryStatus {
  final bool isRecovering;
  final int recoveryAttempts;
  final int maxRecoveryAttempts;
  final DateTime? lastRecoveryAttempt;
  final DateTime? lastSuccessfulConnection;
  final List<CameraException> recentErrors;
  final List<String> recoveryLog;
  
  const RecoveryStatus({
    required this.isRecovering,
    required this.recoveryAttempts,
    required this.maxRecoveryAttempts,
    this.lastRecoveryAttempt,
    this.lastSuccessfulConnection,
    required this.recentErrors,
    required this.recoveryLog,
  });
  
  /// Check if recovery is possible
  bool get canRecover => recoveryAttempts < maxRecoveryAttempts;
  
  /// Get recovery progress percentage
  double get recoveryProgress {
    if (maxRecoveryAttempts == 0) return 0.0;
    return (recoveryAttempts / maxRecoveryAttempts) * 100.0;
  }
  
  /// Get time since last recovery attempt
  Duration? get timeSinceLastAttempt {
    if (lastRecoveryAttempt == null) return null;
    return DateTime.now().difference(lastRecoveryAttempt!);
  }
  
  /// Get time since last successful connection
  Duration? get timeSinceLastSuccess {
    if (lastSuccessfulConnection == null) return null;
    return DateTime.now().difference(lastSuccessfulConnection!);
  }
  
  /// Get error summary
  Map<String, int> get errorSummary {
    final summary = <String, int>{};
    for (final error in recentErrors) {
      final category = error.category.toString().split('.').last;
      summary[category] = (summary[category] ?? 0) + 1;
    }
    return summary;
  }
}
