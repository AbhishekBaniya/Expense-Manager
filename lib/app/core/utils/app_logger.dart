/*
import 'dart:collection';

import 'package:expense_manager/app/core/utils/enums.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

class AppLogEntry {
  final DateTime timestamp;
  final LogLevel level;
  final LogLayer layer;
  final String message;
  final String? traceId;
  final Map<String, dynamic>? context;

  AppLogEntry({
    required this.timestamp,
    required this.level,
    required this.layer,
    required this.message,
    this.traceId,
    this.context,
  });

  String get formattedLine {
    final ts = timestamp.toIso8601String().split('T').last.substring(0, 12);
    final traceTag = traceId != null
        ? ' [trace:${traceId!.substring(0, 8)}]'
        : '';
    final ctxTag = (context != null && context!.isNotEmpty)
        ? ' | $context'
        : '';
    return '[$ts] [${level.name.toUpperCase()}] [${layer.name}]$traceTag $message$ctxTag';
  }
}

class TraceSpan {
  final String traceId;
  final String operationName;
  final LogLayer layer;
  final DateTime startedAt;
  final Stopwatch _stopwatch;
  final Map<String, dynamic> attributes;

  DateTime? endedAt;
  int? durationMs;
  bool isSuccess = true;
  String? errorMessage;

  TraceSpan({
    required this.traceId,
    required this.operationName,
    required this.layer,
    Map<String, dynamic>? attributes,
  }) : startedAt = DateTime.now().toUtc(),
       _stopwatch = Stopwatch()..start(),
       attributes = attributes ?? {};

  void addAttribute(String key, dynamic value) {
    attributes[key] = value;
  }

  void finish({bool success = true, String? error}) {
    if (!_stopwatch.isRunning) return;
    _stopwatch.stop();
    endedAt = DateTime.now().toUtc();
    durationMs = _stopwatch.elapsedMilliseconds;
    isSuccess = success;
    errorMessage = error;
  }
}

abstract interface class IAppLogger {
  RxList<AppLogEntry> get logs;
  RxList<TraceSpan> get traces;

  void log(
    LogLevel level,
    LogLayer layer,
    String message, {
    String? traceId,
    Map<String, dynamic>? context,
  });

  TraceSpan startTrace(
    String operationName, {
    required LogLayer layer,
    Map<String, dynamic>? attributes,
  });

  void endTrace(TraceSpan span, {bool success = true, String? error});

  /// Helper to automatically trace any async operation with timing & error capture.
  Future<T> traceAsync<T>(
    String operationName, {
    required LogLayer layer,
    Map<String, dynamic>? attributes,
    required Future<T> Function(TraceSpan span) action,
  });

  void clearAll();
  String exportLogsAsText();
}

class AppLoggerImpl implements IAppLogger {
  static const int _maxEntries = 500;
  final _uuid = const Uuid();

  @override
  final logs = <AppLogEntry>[].obs;

  @override
  final traces = <TraceSpan>[].obs;

  final _logBuffer = ListQueue<AppLogEntry>(_maxEntries);
  final _traceBuffer = ListQueue<TraceSpan>(200);

  @override
  void log(
    LogLevel level,
    LogLayer layer,
    String message, {
    String? traceId,
    Map<String, dynamic>? context,
  }) {
    final entry = AppLogEntry(
      timestamp: DateTime.now().toUtc(),
      level: level,
      layer: layer,
      message: message,
      traceId: traceId,
      context: context,
    );

    if (_logBuffer.length >= _maxEntries) {
      _logBuffer.removeFirst();
    }
    _logBuffer.addLast(entry);
    logs.assignAll(_logBuffer.toList().reversed);

    if (kDebugMode) {
      debugPrint(entry.formattedLine);
    }
  }

  @override
  TraceSpan startTrace(
    String operationName, {
    required LogLayer layer,
    Map<String, dynamic>? attributes,
  }) {
    final span = TraceSpan(
      traceId: _uuid.v4(),
      operationName: operationName,
      layer: layer,
      attributes: attributes,
    );

    if (_traceBuffer.length >= 200) {
      _traceBuffer.removeFirst();
    }
    _traceBuffer.addLast(span);
    traces.assignAll(_traceBuffer.toList().reversed);

    log(
      LogLevel.debug,
      layer,
      'START → $operationName',
      traceId: span.traceId,
      context: attributes,
    );
    return span;
  }

  @override
  void endTrace(TraceSpan span, {bool success = true, String? error}) {
    span.finish(success: success, error: error);
    traces.refresh();

    log(
      success ? LogLevel.info : LogLevel.error,
      span.layer,
      'END ← ${span.operationName} (${span.durationMs}ms) ${success ? "OK" : "FAILED: $error"}',
      traceId: span.traceId,
      context: span.attributes,
    );
  }

  @override
  Future<T> traceAsync<T>(
    String operationName, {
    required LogLayer layer,
    Map<String, dynamic>? attributes,
    required Future<T> Function(TraceSpan span) action,
  }) async {
    final span = startTrace(
      operationName,
      layer: layer,
      attributes: attributes,
    );
    try {
      final result = await action(span);
      endTrace(span, success: true);
      return result;
    } catch (e) {
      endTrace(span, success: false, error: e.toString());
      rethrow;
    }
  }

  @override
  void clearAll() {
    _logBuffer.clear();
    _traceBuffer.clear();
    logs.clear();
    traces.clear();
  }

  @override
  String exportLogsAsText() {
    return _logBuffer.map((e) => e.formattedLine).join('\n');
  }
}
*/
import 'dart:collection';

import 'package:expense_manager/app/core/utils/enums.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

class AppLogEntry {
  final DateTime timestamp;
  final LogLevel level;
  final LogLayer layer;
  final String message;
  final String? traceId;
  final Map<String, dynamic>? context;

  AppLogEntry({
    required this.timestamp,
    required this.level,
    required this.layer,
    required this.message,
    this.traceId,
    this.context,
  });

  String get formattedLine {
    final ts = timestamp.toIso8601String().split('T').last.substring(0, 12);
    final traceTag = traceId != null
        ? ' [trace:${traceId!.substring(0, 8)}]'
        : '';
    final ctxTag = (context != null && context!.isNotEmpty)
        ? ' | $context'
        : '';
    return '[$ts] [${level.name.toUpperCase()}] [${layer.name}]$traceTag $message$ctxTag';
  }
}

class TraceSpan {
  final String traceId;
  final String operationName;
  final LogLayer layer;
  final DateTime startedAt;
  final Stopwatch _stopwatch;
  final Map<String, dynamic> attributes;

  DateTime? endedAt;
  int? durationMs;
  bool isSuccess = true;
  String? errorMessage;

  TraceSpan({
    required this.traceId,
    required this.operationName,
    required this.layer,
    Map<String, dynamic>? attributes,
  }) : startedAt = DateTime.now().toUtc(),
       _stopwatch = Stopwatch()..start(),
       attributes = attributes ?? {};

  void addAttribute(String key, dynamic value) {
    attributes[key] = value;
  }

  void finish({bool success = true, String? error}) {
    if (!_stopwatch.isRunning) return;
    _stopwatch.stop();
    endedAt = DateTime.now().toUtc();
    durationMs = _stopwatch.elapsedMilliseconds;
    isSuccess = success;
    errorMessage = error;
  }
}

abstract interface class IAppLogger {
  RxList<AppLogEntry> get logs;
  RxList<TraceSpan> get traces;

  void log(
    LogLevel level,
    LogLayer layer,
    String message, {
    String? traceId,
    Map<String, dynamic>? context,
  });

  TraceSpan startTrace(
    String operationName, {
    required LogLayer layer,
    Map<String, dynamic>? attributes,
  });

  void endTrace(TraceSpan span, {bool success = true, String? error});

  /// Helper to automatically trace any async operation with timing & error capture.
  Future<T> traceAsync<T>(
    String operationName, {
    required LogLayer layer,
    Map<String, dynamic>? attributes,
    required Future<T> Function(TraceSpan span) action,
  });

  void clearAll();
  String exportLogsAsText();
}

class AppLoggerImpl implements IAppLogger {
  static const int _maxEntries = 500;
  final _uuid = const Uuid();

  @override
  final logs = <AppLogEntry>[].obs;

  @override
  final traces = <TraceSpan>[].obs;

  final _logBuffer = ListQueue<AppLogEntry>(_maxEntries);
  final _traceBuffer = ListQueue<TraceSpan>(200);

  @override
  void log(
    LogLevel level,
    LogLayer layer,
    String message, {
    String? traceId,
    Map<String, dynamic>? context,
  }) {
    final entry = AppLogEntry(
      timestamp: DateTime.now().toUtc(),
      level: level,
      layer: layer,
      message: message,
      traceId: traceId,
      context: context,
    );

    if (_logBuffer.length >= _maxEntries) {
      _logBuffer.removeFirst();
    }
    _logBuffer.addLast(entry);
    logs.assignAll(_logBuffer.toList().reversed);

    if (kDebugMode) {
      debugPrint(entry.formattedLine);
    }

    // Forward breadcrumbs and non-fatal errors to Firebase Crashlytics
    FirebaseCrashlytics.instance.log(entry.formattedLine);

    if (level == LogLevel.error) {
      if (traceId != null) {
        FirebaseCrashlytics.instance.setCustomKey('last_trace_id', traceId);
      }
      FirebaseCrashlytics.instance.setCustomKey('last_error_layer', layer.name);
      FirebaseCrashlytics.instance.recordError(
        Exception(message),
        StackTrace.current,
        reason: 'Logged error in ${layer.name}',
        fatal: false,
      );
    }
  }

  @override
  TraceSpan startTrace(
    String operationName, {
    required LogLayer layer,
    Map<String, dynamic>? attributes,
  }) {
    final span = TraceSpan(
      traceId: _uuid.v4(),
      operationName: operationName,
      layer: layer,
      attributes: attributes,
    );

    if (_traceBuffer.length >= 200) {
      _traceBuffer.removeFirst();
    }
    _traceBuffer.addLast(span);
    traces.assignAll(_traceBuffer.toList().reversed);

    log(
      LogLevel.debug,
      layer,
      'START → $operationName',
      traceId: span.traceId,
      context: attributes,
    );
    return span;
  }

  @override
  void endTrace(TraceSpan span, {bool success = true, String? error}) {
    span.finish(success: success, error: error);
    traces.refresh();

    log(
      success ? LogLevel.info : LogLevel.error,
      span.layer,
      'END ← ${span.operationName} (${span.durationMs}ms) ${success ? "OK" : "FAILED: $error"}',
      traceId: span.traceId,
      context: span.attributes,
    );
  }

  @override
  Future<T> traceAsync<T>(
    String operationName, {
    required LogLayer layer,
    Map<String, dynamic>? attributes,
    required Future<T> Function(TraceSpan span) action,
  }) async {
    final span = startTrace(
      operationName,
      layer: layer,
      attributes: attributes,
    );
    try {
      final result = await action(span);
      endTrace(span, success: true);
      return result;
    } catch (e) {
      endTrace(span, success: false, error: e.toString());
      rethrow;
    }
  }

  @override
  void clearAll() {
    _logBuffer.clear();
    _traceBuffer.clear();
    logs.clear();
    traces.clear();
  }

  @override
  String exportLogsAsText() {
    return _logBuffer.map((e) => e.formattedLine).join('\n');
  }
}
