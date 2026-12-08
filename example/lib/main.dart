import 'package:material_ui/material_ui.dart';

import 'eink_theme.dart';
import 'l10n/app_delegates.dart';
import 'l10n/app_localizations.dart';
import 'router/router.dart';

void main() {
  runApp(const OnyxDeviceExampleApp());
}

class OnyxDeviceExampleApp extends StatelessWidget {
  const OnyxDeviceExampleApp({super.key, this.locale});

  /// Lets tests set the locale explicitly; follows the system when null.
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildEinkTheme(Brightness.light),
      darkTheme: buildEinkTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (deviceLocale, supportedLocales) {
        if (deviceLocale == null) return supportedLocales.first;
        if (deviceLocale.languageCode == 'zh') {
          final isHant =
              deviceLocale.scriptCode == 'Hant' ||
              const <String>{
                'TW',
                'HK',
                'MO',
              }.contains(deviceLocale.countryCode);
          return isHant
              ? const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')
              : const Locale('zh');
        }
        for (final supported in supportedLocales) {
          if (supported.languageCode == deviceLocale.languageCode) {
            return supported;
          }
        }
        return supportedLocales.first;
      },
      routerConfig: router,
    );
  }
}
