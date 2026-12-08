import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onyx_device_plugin_example/l10n/app_delegates.dart';
import 'package:onyx_device_plugin_example/l10n/app_localizations.dart';

void main() {
  final cases = <String, (Locale locale, String deviceInfo)>{
    'English': (const Locale('en'), 'Device information'),
    '简体中文': (const Locale('zh'), '设备信息'),
    '繁體中文': (
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      '裝置資訊',
    ),
  };

  for (final entry in cases.entries) {
    testWidgets('${entry.key} resolves AppLocalizations', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: entry.value.$1,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) =>
                Text(AppLocalizations.of(context)!.moduleDeviceInfoTitle),
          ),
        ),
      );

      expect(find.text(entry.value.$2), findsOneWidget);
    });
  }

  testWidgets('unsupported locale falls back to English', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) =>
              Text(AppLocalizations.of(context)!.moduleDeviceInfoTitle),
        ),
      ),
    );

    expect(find.text('Device information'), findsOneWidget);
  });
}
