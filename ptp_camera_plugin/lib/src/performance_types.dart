/// Performance metrics for camera operations
class PerformanceMetrics {
  double currentFrameRate;
  int memoryUsage;
  double cpuUsage;
  int averageLatency;
  List<String> performanceIssues;

  PerformanceMetrics({
    this.currentFrameRate = 0.0,
    this.memoryUsage = 0,
    this.cpuUsage = 0.0,
    this.averageLatency = 0,
    List<String>? performanceIssues,
  }) : performanceIssues = performanceIssues ?? [];

  /// Update frame rate
  void updateFrameRate(double frameRate) {
    currentFrameRate = frameRate;
  }

  /// Update memory usage
  void updateMemoryUsage(int usage) {
    memoryUsage = usage;
  }

  /// Update CPU usage
  void updateCpuUsage(double usage) {
    cpuUsage = usage;
  }

  /// Update average latency
  void updateAverageLatency(int latency) {
    averageLatency = latency;
  }

  /// Add performance issue
  void addIssue(String issue) {
    performanceIssues.add(issue);
  }

  /// Clear performance issues
  void clearIssues() {
    performanceIssues.clear();
  }

  /// Check if performance is acceptable
  bool get isAcceptable {
    return currentFrameRate >= 25.0 &&
           memoryUsage <= 100 * 1024 * 1024 && // 100MB
           cpuUsage <= 50.0 &&
           averageLatency <= 100; // 100ms
  }

  Map<String, dynamic> toMap() {
    return {
      'currentFrameRate': currentFrameRate,
      'memoryUsage': memoryUsage,
      'cpuUsage': cpuUsage,
      'averageLatency': averageLatency,
      'performanceIssues': performanceIssues,
      'isAcceptable': isAcceptable,
    };
  }
}

/// Performance configuration
class PerformanceConfig {
  final double targetFrameRate;
  final double minFrameRate;
  final double maxFrameRate;
  final int maxMemoryUsage;
  final double maxCpuUsage;
  final int maxLatency;
  final Duration monitoringInterval;

  const PerformanceConfig({
    this.targetFrameRate = 30.0,
    this.minFrameRate = 25.0,
    this.maxFrameRate = 60.0,
    this.maxMemoryUsage = 100 * 1024 * 1024, // 100MB
    this.maxCpuUsage = 50.0,
    this.maxLatency = 100, // 100ms
    this.monitoringInterval = const Duration(seconds: 5),
  });

  /// Default configuration
  factory PerformanceConfig.defaultConfig() {
    return const PerformanceConfig();
  }

  /// Aggressive configuration for high performance
  factory PerformanceConfig.aggressive() {
    return const PerformanceConfig(
      targetFrameRate: 60.0,
      minFrameRate: 50.0,
      maxFrameRate: 120.0,
      maxMemoryUsage: 200 * 1024 * 1024, // 200MB
      maxCpuUsage: 80.0,
      maxLatency: 50, // 50ms
      monitoringInterval: Duration(seconds: 2),
    );
  }

  /// Conservative configuration for stability
  factory PerformanceConfig.conservative() {
    return const PerformanceConfig(
      targetFrameRate: 25.0,
      minFrameRate: 20.0,
      maxFrameRate: 30.0,
      maxMemoryUsage: 50 * 1024 * 1024, // 50MB
      maxCpuUsage: 30.0,
      maxLatency: 200, // 200ms
      monitoringInterval: Duration(seconds: 10),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'targetFrameRate': targetFrameRate,
      'minFrameRate': minFrameRate,
      'maxFrameRate': maxFrameRate,
      'maxMemoryUsage': maxMemoryUsage,
      'maxCpuUsage': maxCpuUsage,
      'maxLatency': maxLatency,
      'monitoringInterval': monitoringInterval.inMilliseconds,
    };
  }
}
