import 'package:material_ui/material_ui.dart';

import 'app_localizations.dart';

/// Localization delegates used by the app.
///
/// [AppLocalizations.localizationsDelegates] provides gen-l10n strings. The example uses
/// only material_ui, so its [GlobalMaterialLocalizations.delegates] are added; they
/// already include the matching Cupertino delegate, avoiding a cupertino_ui dependency.
List<LocalizationsDelegate<dynamic>> get appLocalizationsDelegates =>
    <LocalizationsDelegate<dynamic>>[
      ...AppLocalizations.localizationsDelegates,
      ...GlobalMaterialLocalizations.delegates,
    ];
