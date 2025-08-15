import 'dart:async';

import 'exceptions.dart';

/// Test categories for camera validation
enum TestCategory {
  connection,
  liveView,
  capture,
  settings,
  performance,
  stability,
}

/// Test priority levels
enum TestPriority {
  critical,
  high,
  medium,
  low,
}

/// Validation test definition
class ValidationTest {
  final String name;
  final String description;
  final TestCategory category;
  final TestPriority priority;
  final Duration timeout;
  final Future<ValidationResult> Function() execute;

  const ValidationTest({
    required this.name,
    required this.description,
    required this.category,
    required this.priority,
    required this.timeout,
    required this.execute,
  });
}

/// Validation result
class ValidationResult {
  final ValidationTest test;
  final bool success;
  final Duration duration;
  final CameraException? error;
  final Map<String, dynamic>? details;

  const ValidationResult({
    required this.test,
    required this.success,
    required this.duration,
    this.error,
    this.details,
  });

  Map<String, dynamic> toMap() {
    return {
      'testName': test.name,
      'success': success,
      'duration': duration.inMilliseconds,
      'error': error?.toString(),
      'details': details,
    };
  }
}

/// Validation report
class ValidationReport {
  final DateTime timestamp;
  final Duration duration;
  final int totalTests;
  final int passedTests;
  final int failedTests;
  final double successRate;
  final int criticalTests;
  final int criticalPassed;
  final int criticalFailed;
  final List<ValidationResult> results;
  final List<String> recommendations;

  const ValidationReport({
    required this.timestamp,
    required this.duration,
    required this.totalTests,
    required this.passedTests,
    required this.failedTests,
    required this.successRate,
    required this.criticalTests,
    required this.criticalPassed,
    required this.criticalFailed,
    required this.results,
    required this.recommendations,
  });

  /// Get overall grade
  String get grade {
    if (successRate >= 95) return 'A+';
    if (successRate >= 90) return 'A';
    if (successRate >= 85) return 'B+';
    if (successRate >= 80) return 'B';
    if (successRate >= 75) return 'C+';
    if (successRate >= 70) return 'C';
    if (successRate >= 60) return 'D';
    return 'F';
  }

  /// Check if validation was successful
  bool get isSuccessful => successRate >= 80 && criticalFailed == 0;

  /// Get summary
  String get summary {
    if (isSuccessful) {
      return 'Validation passed successfully with $grade grade';
    } else {
      return 'Validation failed with $grade grade';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'duration': duration.inMilliseconds,
      'totalTests': totalTests,
      'passedTests': passedTests,
      'failedTests': failedTests,
      'successRate': successRate,
      'criticalTests': criticalTests,
      'criticalPassed': criticalPassed,
      'criticalFailed': criticalFailed,
      'grade': grade,
      'isSuccessful': isSuccessful,
      'summary': summary,
      'results': results.map((r) => r.toMap()).toList(),
      'recommendations': recommendations,
    };
  }
}
