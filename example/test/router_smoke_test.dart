import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onyx_device_plugin_example/main.dart';
import 'package:onyx_device_plugin_example/pages/device_page.dart';
import 'package:onyx_device_plugin_example/pages/home_page.dart';
import 'package:onyx_device_plugin_example/router/router.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('onyx_device_plugin');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'device.getCapabilities') {
          return const <String, Object?>{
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
        }
        if (call.method == 'getPlatformVersion') return '13';
        return null;
      });

  testWidgets('module tile navigates through generated typed route', (
    tester,
  ) async {
    await tester.pumpWidget(const OnyxDeviceExampleApp(locale: Locale('zh')));
    await tester.pump();
    await tester.pump();

    expect(
      router.routeInformationProvider.value.uri.path,
      HomeRoute().location,
    );

    await tester.tap(find.text('设备信息').first);
    await tester.pump();
    await tester.pump();

    expect(find.byType(DevicePage), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
  });
}
