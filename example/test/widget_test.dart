// Widget tests for the onyx_device_plugin example app.
//
// The platform channel is mocked so the home page can be verified for a fully
// capable device, a non-Onyx device and a failed capability probe.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:onyx_device_plugin_example/eink_theme.dart';
import 'package:onyx_device_plugin_example/l10n/app_delegates.dart';
import 'package:onyx_device_plugin_example/l10n/app_localizations.dart';
import 'package:onyx_device_plugin_example/main.dart';
import 'package:onyx_device_plugin_example/widgets/common.dart';

const _allSupported = <String, Object?>{
  'isOnyxDevice': true,
  'supportsEpd': true,
  'supportsPen': true,
  'supportsFrontLight': true,
  'supportsWarmAndColdLight': true,
  'supportsEac': true,
  'supportsHighContrast': true,
  'supportsWallpaper': true,
  'supportsShutdownImage': true,
  'isReaderInstalled': true,
  'isSystemLauncherInstalled': true,
  'isSettingsComponentAvailable': true,
};

final _noneSupported = <String, Object?>{
  for (final key in _allSupported.keys) key: false,
};

const _modules = <String>[
  '设备信息',
  '屏幕刷新',
  '前光与色温',
  '系统集成',
  '内容与阅读',
  'EAC 应用优化',
  '低延迟手写',
  '墨水屏 WebView',
  '电源与屏保',
  'SDK 高级能力',
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('onyx_device_plugin');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  Object? capabilities = _allSupported;
  var failProbe = false;

  setUp(() {
    capabilities = _allSupported;
    failProbe = false;
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'device.getCapabilities':
          if (failProbe) {
            throw PlatformException(code: 'PROBE_FAILED', message: 'boom');
          }
          return capabilities;
        case 'getPlatformVersion':
          return '13';
      }
      return null;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  Future<void> pumpHome(WidgetTester tester) async {
    await tester.pumpWidget(const OnyxDeviceExampleApp(locale: Locale('zh')));
    // Flush the mocked method-channel replies (capabilities + platform version).
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  testWidgets('home page renders every module and the capability overview', (
    tester,
  ) async {
    await pumpHome(tester);

    expect(find.text('文石设备插件'), findsOneWidget);
    expect(find.text('功能模块'), findsOneWidget);
    expect(find.text('12/12 可用'), findsOneWidget);
    expect(find.text('已支持 12 / 12 项能力'), findsOneWidget);
    expect(find.text('查看能力明细'), findsOneWidget);
    expect(find.text('10 / 10 个可用'), findsOneWidget);

    for (final title in _modules) {
      final finder = find.text(title);
      if (finder.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          finder,
          240,
          scrollable: find.byType(Scrollable).first,
        );
      }
      expect(finder, findsOneWidget, reason: 'missing module: $title');
    }

    await tester.scrollUntilVisible(
      find.text('演示提示'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('演示提示'), findsOneWidget);
  });

  testWidgets('home page marks unsupported modules on a non-Onyx device', (
    tester,
  ) async {
    capabilities = _noneSupported;
    await pumpHome(tester);

    expect(find.text('0/12 可用'), findsOneWidget);
    expect(find.text('已支持 0 / 12 项能力'), findsOneWidget);
    expect(find.text('2 / 10 个可用'), findsOneWidget);
    expect(find.textContaining('当前设备未识别为文石设备'), findsOneWidget);
    expect(find.text('当前设备不支持'), findsWidgets);
    expect(find.text('能力探测失败'), findsNothing);
  });

  testWidgets('home page handles a malformed capability payload', (
    tester,
  ) async {
    capabilities = 'not-a-map';
    await pumpHome(tester);

    expect(find.textContaining('能力探测失败'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
  });

  testWidgets('home page can retry a failed capability probe', (tester) async {
    failProbe = true;
    await pumpHome(tester);

    expect(find.textContaining('能力探测失败'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);

    failProbe = false;
    await tester.tap(find.text('重试'));
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('能力探测失败'), findsNothing);
    expect(find.text('12/12 可用'), findsOneWidget);
  });

  testWidgets('app shell configures generated localizations', (tester) async {
    await pumpHome(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.localizationsDelegates, contains(AppLocalizations.delegate));
    expect(
      app.localizationsDelegates,
      contains(GlobalMaterialLocalizations.delegate),
    );
    expect(app.supportedLocales, contains(const Locale('zh')));
    expect(app.supportedLocales, contains(const Locale('en')));
    expect(
      app.supportedLocales,
      contains(
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      ),
    );
    expect(app.theme?.splashFactory, NoSplash.splashFactory);
    expect(app.builder, isNull);

    final context = tester.element(find.text('功能模块'));
    expect(
      MaterialLocalizations.of(context),
      isA<GlobalMaterialLocalizations>(),
    );
  });

  testWidgets('e-ink theme removes shadows, ripples and animations', (
    tester,
  ) async {
    await pumpHome(tester);

    final theme = tester.widget<MaterialApp>(find.byType(MaterialApp)).theme!;
    expect(theme.colorScheme.shadow, Colors.transparent);
    expect(theme.colorScheme.scrim, Colors.transparent);
    expect(theme.colorScheme.surfaceTint, Colors.transparent);
    expect(theme.shadowColor, Colors.transparent);
    expect(theme.splashFactory, NoSplash.splashFactory);
    expect(theme.highlightColor, Colors.transparent);
    expect(theme.hoverColor, Colors.transparent);
    expect(theme.focusColor, Colors.transparent);
    expect(theme.cardTheme.elevation, 0);
    expect(theme.cardTheme.shadowColor, Colors.transparent);
    expect(theme.cardTheme.surfaceTintColor, Colors.transparent);
    expect(theme.appBarTheme.elevation, 0);
    expect(theme.appBarTheme.scrolledUnderElevation, 0);
    expect(theme.bottomSheetTheme.elevation, 0);
    expect(theme.bottomSheetTheme.modalElevation, 0);
    expect(theme.chipTheme.elevation, 0);
    expect(theme.chipTheme.pressElevation, 0);
    expect(theme.dialogTheme.elevation, 0);
    expect(theme.filledButtonTheme.style?.animationDuration, Duration.zero);
    expect(
      theme.filledButtonTheme.style?.overlayColor?.resolve(<WidgetState>{
        WidgetState.pressed,
      }),
      Colors.transparent,
    );
    expect(theme.tooltipTheme.triggerMode, TooltipTriggerMode.manual);
    for (final builder in theme.pageTransitionsTheme.builders.values) {
      expect(builder, isA<NoAnimationPageTransitionsBuilder>());
      expect(builder.transitionDuration, Duration.zero);
    }

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(RefreshIndicator), findsNothing);
    expect(find.byType(ExpansionTile), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('DemoResultBar stays static without SnackBar', (tester) async {
    final notifier = DemoResultNotifier(null);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildEinkTheme(Brightness.light),
        locale: const Locale('zh'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DemoResultScope(
          notifier: notifier,
          child: Column(
            children: [
              ActionButton(label: '读取', onPressed: () async => 'OK'),
              ValueListenableBuilder<DemoResult?>(
                valueListenable: notifier,
                builder: (context, result, _) => result == null
                    ? const SizedBox.shrink()
                    : DemoResultBar(
                        result: result,
                        onClear: () => notifier.value = null,
                      ),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('读取'));
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('读取：OK'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(notifier.value, isNull);
  });
}
