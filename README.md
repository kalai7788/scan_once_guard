# scan_once_guard

Suppress repeated barcode events with per-code cooldowns and an in-flight action guard for Dart and Flutter.

## Install from GitHub

Add this entry to your app’s dependencies in pubspec.yaml and run `flutter pub get`. Pin a reviewed commit instead of main for reproducible builds.

~~~yaml
dependencies:
  scan_once_guard:
    git:
      url: https://github.com/kalai7788/scan_once_guard.git
      ref: main
~~~

## Using it with [mobile_scanner](https://pub.dev/packages/mobile_scanner)

This is an independent helper. Add the plugin separately and import `package:scan_once_guard/scan_once_guard.dart`. The snippet uses app-specific callbacks and assumes the plugin is imported.

~~~dart
final guard = ScanOnceGuard(cooldown: const Duration(seconds: 2));
Future<void> onBarcode(String code) async {
  await guard.run(code, () => openProduct(code));
}
~~~

Keep one guard per scanner screen and call guard.dispose() on teardown. The cooldown starts after success. A failed action can retry immediately. Different codes may run concurrently.

## Tests

Run `dart pub get` and `dart test` in this repository. See the [test cases](test/scan_once_guard_test.dart) for executable examples.

[MIT license](LICENSE)
