import 'dart:async';
import 'package:flutter/foundation.dart';

/// Performance optimization utilities

/// Debouncer - prevents rapid function calls
class Debouncer {
  final int milliseconds;
  Timer? _timer;

  Debouncer({required this.milliseconds});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }

  void dispose() {
    _timer?.cancel();
  }
}

/// Throttler - limits function call frequency
class Throttler {
  final int milliseconds;
  Timer? _timer;
  bool _isThrottled = false;

  Throttler({required this.milliseconds});

  void run(VoidCallback action) {
    if (!_isThrottled) {
      action();
      _isThrottled = true;
      _timer = Timer(Duration(milliseconds: milliseconds), () {
        _isThrottled = false;
      });
    }
  }

  void dispose() {
    _timer?.cancel();
  }
}

/// Memoization cache for expensive computations
class MemoCache<K, V> {
  final Map<K, V> _cache = {};
  final int maxSize;

  MemoCache({this.maxSize = 100});

  V? get(K key) => _cache[key];

  void set(K key, V value) {
    if (_cache.length >= maxSize) {
      _cache.remove(_cache.keys.first);
    }
    _cache[key] = value;
  }

  void clear() => _cache.clear();
}

/// Helper to run heavy computations in isolate
Future<T> runInBackground<T>(T Function() computation) async {
  return await compute((_) => computation(), null);
}
