import 'dart:async';

/// Rejects concurrent or recently completed actions for the same code.
class ScanOnceGuard {
  ScanOnceGuard({this.cooldown = const Duration(seconds: 2)}) {
    if (cooldown.isNegative) throw ArgumentError.value(cooldown);
  }
  final Duration cooldown;
  final _running = <String>{};
  final _waiting = <String, Timer>{};
  bool _closed = false;

  Future<bool> run(String code, FutureOr<void> Function() action) async {
    if (_closed || code.trim().isEmpty || _waiting.containsKey(code) ||
        !_running.add(code)) return false;
    try {
      await action();
      if (!_closed && cooldown > Duration.zero) {
        _waiting[code] = Timer(cooldown, () => _waiting.remove(code));
      }
      return true;
    } finally {
      _running.remove(code);
    }
  }

  void dispose() {
    _closed = true;
    for (final timer in _waiting.values) {
      timer.cancel();
    }
    _waiting.clear();
  }
}
