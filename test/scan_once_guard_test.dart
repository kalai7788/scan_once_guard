import 'dart:async';
import 'package:test/test.dart';
import 'package:scan_once_guard/scan_once_guard.dart';

void main() {
  test('A B A only processes two codes', () async {
    final guard = ScanOnceGuard(cooldown: const Duration(minutes: 1));
    addTearDown(guard.dispose);
    final seen = <String>[];
    for (final code in ['A', 'B', 'A']) {
      await guard.run(code, () => seen.add(code));
    }
    expect(seen, ['A', 'B']);
  });
  test('failure unlocks the code and concurrent calls are blocked', () async {
    final guard = ScanOnceGuard();
    addTearDown(guard.dispose);
    final wait = Completer<void>();
    final first = guard.run('A', () => wait.future);
    expect(await guard.run('A', () {}), isFalse);
    wait.completeError(StateError('retry'));
    await expectLater(first, throwsStateError);
    expect(await guard.run('A', () {}), isTrue);
  });
}
