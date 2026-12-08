// Device performance test: environment snapshot, API latency, concurrency and long loops.
// Also covers large point batches and PlatformView creation cost.
//
// Run: cd example && flutter test integration_test/device_performance_test.dart -d <deviceId>
// Results are logged with [PERF] / [ENV] prefixes for reporting.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:onyx_device_plugin/onyx_device_plugin.dart';

const plugin = OnyxDevicePlugin();

Future<int> _measure(Future<void> Function() action) async {
  final watch = Stopwatch()..start();
  await action();
  watch.stop();
  return watch.elapsedMilliseconds;
}

Future<T> _waitController<T>(WidgetTester tester, Completer<T> ready) async {
  for (var i = 0; i < 100 && !ready.isCompleted; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(ready.isCompleted, true, reason: 'PlatformView 未在 10 秒内创建');
  return ready.future;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('environment snapshot', (tester) async {
    final info = await plugin.device.getDeviceInfo();
    final status = await plugin.device.getStatus();
    final storage = await plugin.device.getStorageInfo();
    final capabilities = await plugin.device.getCapabilities();
    final metrics = await plugin.epd.getScreenMetrics();
    debugPrint(
      '[ENV] model=${info.manufacturer}/${info.model} '
      'android=${info.androidRelease} sdk=${info.sdkInt} '
      'pkg=${info.packageName}',
    );
    debugPrint(
      '[ENV] serial=${status.serial} cpu=${status.cpuId} '
      'battery=${status.batteryPercent}% dpi=${status.densityDpi} '
      'interactive=${status.isInteractive} landscape=${status.isLandscape} '
      'autoRotate=${status.autoRotationEnabled} '
      'multiWindow=${status.multiWindow}',
    );
    debugPrint(
      '[ENV] storage=${storage.externalStoragePath} '
      'state=${storage.externalStorageState} root=${storage.storageRootPath}',
    );
    debugPrint(
      '[ENV] epd=${metrics.epdWidth}x${metrics.epdHeight} '
      'touch=${metrics.touchWidth}x${metrics.touchHeight}',
    );
    debugPrint(
      '[ENV] capabilities onyx=${capabilities.isOnyxDevice} '
      'pen=${capabilities.supportsPen} epd=${capabilities.supportsEpd} '
      'frontLight=${capabilities.supportsFrontLight} '
      'eac=${capabilities.supportsEac}',
    );
    final light = await plugin.frontLight.getState();
    debugPrint(
      '[ENV] frontLight type=${light.type.name} channels='
      '${light.channels.map((c) => '${c.channel.nativeName}:${c.value}/${c.max}:on=${c.isOn}').join(',')}',
    );
    final epd = await plugin.epd.getStatus();
    debugPrint(
      '[ENV] epdStatus supportRegal=${epd.supportRegal} '
      'regalEnabled=${epd.regalEnabled} night=${epd.nightModeSupported} '
      'gcInterval=${epd.gcInterval} ctp=${epd.ctpPowerOn}',
    );
    expect(info.model, isNotEmpty);
  });

  testWidgets('API latency (single + average over 10 calls)', (tester) async {
    final firstCapabilities = await _measure(() async {
      await plugin.device.getCapabilities();
    });
    debugPrint('[PERF] device.getCapabilities first=$firstCapabilities ms');

    final probes = <String, Future<void> Function()>{
      'device.getStatus': () async => plugin.device.getStatus(),
      'epd.getStatus': () async => plugin.epd.getStatus(),
      'epd.getScreenMetrics': () async => plugin.epd.getScreenMetrics(),
      'frontLight.getState': () async => plugin.frontLight.getState(),
      'system.getRotation': () async => plugin.system.getRotation(),
      'power.isWakeLockHeld': () async => plugin.power.isWakeLockHeld(),
    };
    for (final entry in probes.entries) {
      final samples = <int>[];
      for (var i = 0; i < 10; i++) {
        samples.add(await _measure(entry.value));
      }
      final total = samples.reduce((a, b) => a + b);
      final max = samples.reduce((a, b) => a > b ? a : b);
      debugPrint(
        '[PERF] ${entry.key} avg=${(total / samples.length).toStringAsFixed(1)} '
        'ms max=$max ms',
      );
      expect(total, greaterThanOrEqualTo(0));
    }
  });

  testWidgets('20 concurrent API calls complete without errors', (
    tester,
  ) async {
    final futures = <Future<void>>[];
    for (var i = 0; i < 10; i++) {
      futures.add(plugin.device.getStatus().then((_) {}));
      futures.add(plugin.epd.getStatus().then((_) {}));
    }
    final elapsed = await _measure(() async {
      await Future.wait(futures);
    });
    debugPrint('[PERF] 20 concurrent calls=$elapsed ms');
    expect(futures, hasLength(20));
  });

  testWidgets('200 sequential API calls stay stable', (tester) async {
    final watch = Stopwatch()..start();
    var failures = 0;
    for (var i = 0; i < 200; i++) {
      try {
        await plugin.power.isWakeLockHeld();
      } on PlatformException catch (error) {
        failures++;
        debugPrint('[PERF] sequential failure at $i: ${error.code}');
      }
    }
    watch.stop();
    debugPrint(
      '[PERF] 200 sequential calls=${watch.elapsedMilliseconds} ms '
      'avg=${(watch.elapsedMilliseconds / 200).toStringAsFixed(1)} ms '
      'failures=$failures',
    );
    expect(failures, 0);
  });

  testWidgets('large stroke filtering performance', (tester) async {
    final ready = Completer<OnyxPenController>();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 400,
            height: 600,
            child: OnyxPenView(onViewCreated: ready.complete),
          ),
        ),
      ),
    );
    final controller = await _waitController(tester, ready);

    for (final count in <int>[500, 2000, 5000]) {
      final points = List<OnyxPenPoint>.generate(
        count,
        (i) => OnyxPenPoint(
          x: i.toDouble(),
          y: (i % 50).toDouble(),
          pressure: 0.5,
          size: 1,
          timestamp: i,
        ),
      );
      final elapsed = await _measure(() async {
        final result = await controller.filterStrokePoints(points);
        expect(result.originalCount, count);
      });
      debugPrint('[PERF] filterStrokePoints($count)=$elapsed ms');
      expect(elapsed, lessThan(10000), reason: '$count 点滤波耗时超限');
    }

    final elapsed = await _measure(() async {
      await controller.computeStrokePoints(
        OnyxPenStyle.marker,
        List<OnyxPenPoint>.generate(
          1000,
          (i) => OnyxPenPoint(
            x: i.toDouble(),
            y: (i % 50).toDouble(),
            pressure: 0.5,
            size: 1,
            timestamp: i,
          ),
        ),
        3,
      );
    });
    debugPrint('[PERF] computeStrokePoints(1000)=$elapsed ms');
  });

  testWidgets('PlatformView creation latency', (tester) async {
    final watch = Stopwatch()..start();
    final ready = Completer<OnyxPenController>();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 400,
            height: 600,
            child: OnyxPenView(onViewCreated: ready.complete),
          ),
        ),
      ),
    );
    await _waitController(tester, ready);
    watch.stop();
    debugPrint('[PERF] OnyxPenView created=${watch.elapsedMilliseconds} ms');
    expect(watch.elapsedMilliseconds, lessThan(15000));
  });

  testWidgets('error paths on device', (tester) async {
    // Missing file must produce a structured error, not a crash
    try {
      await plugin.reader.openBook('/sdcard/__onyx_missing__.pdf');
      debugPrint('[ERR] reader.openBook unexpectedly succeeded');
    } on PlatformException catch (error) {
      debugPrint('[ERR] reader.openBook code=${error.code}');
      expect(error.code, isNotEmpty);
    }
    expect(
      await plugin.screenResource.checkImageFile('/sdcard/__missing__.png'),
      false,
    );
    try {
      await plugin.reader.queryProgress('/sdcard/__missing__.pdf');
      debugPrint('[ERR] queryProgress returned empty for missing file');
    } on PlatformException catch (error) {
      debugPrint('[ERR] queryProgress code=${error.code}');
    }
  });
}
