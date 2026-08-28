import 'dart:async';

/// Model representing a custom performance trace span.
class TraceSpan {
  final String name;
  final DateTime startTime;
  DateTime? endTime;
  final Map<String, int> metrics;
  final Map<String, String> attributes;

  TraceSpan({
    required this.name,
    required this.startTime,
    this.endTime,
    Map<String, int>? metrics,
    Map<String, String>? attributes,
  })  : metrics = metrics ?? {},
        attributes = attributes ?? {};

  int get durationMs =>
      (endTime ?? DateTime.now()).difference(startTime).inMilliseconds;

  void putMetric(String metricName, int value) {
    metrics[metricName] = value;
  }

  void incrementMetric(String metricName, [int by = 1]) {
    metrics[metricName] = (metrics[metricName] ?? 0) + by;
  }

  void setAttribute(String key, String value) {
    attributes[key] = value;
  }

  void stop() {
    endTime = DateTime.now();
  }
}

/// Abstract contract for Firebase Performance & Crashlytics monitoring.
abstract class PerformanceMonitoringService {
  TraceSpan startTrace(String name);
  void stopTrace(String name);
  void putMetric(String traceName, String metricName, int value);
  void setAttribute(String traceName, String key, String value);
  void recordBreadcrumb(String message, {Map<String, dynamic>? data});
  List<TraceSpan> get completedTraces;
  List<String> get breadcrumbs;
}

/// Mock / In-Memory implementation of PerformanceMonitoringService for tests and local execution.
class MockPerformanceMonitoringService implements PerformanceMonitoringService {
  final Map<String, TraceSpan> _activeTraces = {};
  final List<TraceSpan> _completedTraces = [];
  final List<String> _breadcrumbs = [];

  @override
  TraceSpan startTrace(String name) {
    final trace = TraceSpan(name: name, startTime: DateTime.now());
    _activeTraces[name] = trace;
    return trace;
  }

  @override
  void stopTrace(String name) {
    final trace = _activeTraces.remove(name);
    if (trace != null) {
      trace.stop();
      _completedTraces.add(trace);
    }
  }

  @override
  void putMetric(String traceName, String metricName, int value) {
    _activeTraces[traceName]?.putMetric(metricName, value);
  }

  @override
  void setAttribute(String traceName, String key, String value) {
    _activeTraces[traceName]?.setAttribute(key, value);
  }

  @override
  void recordBreadcrumb(String message, {Map<String, dynamic>? data}) {
    final timestamp = DateTime.now().toIso8601String();
    final log = data != null ? '[$timestamp] $message -> $data' : '[$timestamp] $message';
    _breadcrumbs.add(log);
  }

  @override
  List<TraceSpan> get completedTraces => List.unmodifiable(_completedTraces);

  @override
  List<String> get breadcrumbs => List.unmodifiable(_breadcrumbs);
}
