import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

import 'package:onyx_device_plugin/onyx_device_plugin.dart';

import '../router/router.dart';
import '../widgets/common.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

Map<String, String> _capabilityLabels(AppLocalizations l10n) =>
    <String, String>{
      'onyxDevice': l10n.capabilityOnyxDevice,
      'epd': l10n.capabilityEpd,
      'pen': l10n.capabilityPen,
      'frontLight': l10n.capabilityFrontLight,
      'warmAndColdLight': l10n.capabilityWarmAndColdLight,
      'eac': l10n.capabilityEac,
      'highContrast': l10n.capabilityHighContrast,
      'wallpaper': l10n.capabilityWallpaper,
      'shutdownImage': l10n.capabilityShutdownImage,
      'reader': l10n.capabilityReader,
      'systemLauncher': l10n.capabilitySystemLauncher,
      'settingsComponent': l10n.capabilitySettingsComponent,
    };

class _HomePageState extends State<HomePage> {
  static const _plugin = OnyxDevicePlugin();

  OnyxCapabilities? _capabilities;
  String? _platformVersion;
  String? _error;
  bool _loading = false;
  bool _showDetails = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_loading) return;
    _loading = true;
    try {
      final capabilities = await _plugin.device.getCapabilities();
      final version = await _plugin.getPlatformVersion();
      if (!mounted) return;
      setState(() {
        _capabilities = capabilities;
        _platformVersion = version;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      _loading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final capabilities = _capabilities;
    final modules = _modules(capabilities, l10n);
    final availableModules = modules.where((m) => m.supported ?? true).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.appTitle),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            tooltip: AppLocalizations.of(context)!.recheckCapabilities,
          ),
        ],
      ),
      body: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          FeatureCard(
            title: AppLocalizations.of(context)!.deviceOverview,
            subtitle: 'Android ${_platformVersion ?? '-'}',
            trailing: _CapabilityChip(capabilities: capabilities),
            children: [_buildOverview(theme, capabilities, l10n)],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Text(
                  AppLocalizations.of(context)!.functionModules,
                  style: TextStyle(fontSize: 13),
                ),
                const Spacer(),
                Text(
                  l10n.modulesAvailable(availableModules, modules.length),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          for (final module in modules)
            _ModuleTile(
              icon: module.icon,
              title: module.title,
              subtitle: module.subtitle,
              supported: module.supported,
              unsupportedHint: module.unsupportedHint,
              onTap: () => module.route.push(context),
            ),
          FeatureCard(
            title: l10n.demoTips,
            subtitle: l10n.demoTipsHint,
            children: [
              _TipRow(icon: Icons.notifications_none, text: l10n.tipResultBar),
              _TipRow(
                icon: Icons.lock_outline,
                text: AppLocalizations.of(context)!.tipEac,
              ),
              _TipRow(
                icon: Icons.phone_android_outlined,
                text: AppLocalizations.of(context)!.tipPenWebView,
              ),
              _TipRow(
                icon: Icons.menu_book_outlined,
                text: AppLocalizations.of(context)!.tipPlatformView,
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildOverview(
    ThemeData theme,
    OnyxCapabilities? capabilities,
    AppLocalizations l10n,
  ) {
    if (_error != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.probeFailed(_error ?? ''),
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.tonalIcon(
              onPressed: _load,
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(l10n.retry),
            ),
          ),
        ],
      );
    }
    if (capabilities == null) {
      return EinkLoadingText(l10n.probingCapabilities);
    }

    final supportMap = capabilities.toSupportMap();
    final supported = supportMap.values.where((value) => value).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!capabilities.isOnyxDevice)
          ResultBanner(message: l10n.unsupportedDeviceNotice, isError: true),
        Text(
          l10n.capabilitiesSupported(supported, supportMap.length),
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.tonalIcon(
            onPressed: () => setState(() => _showDetails = !_showDetails),
            icon: Icon(
              _showDetails ? Icons.expand_less : Icons.expand_more,
              size: 18,
            ),
            label: Text(_showDetails ? l10n.hideDetails : l10n.viewDetails),
          ),
        ),
        // Expand or collapse instantly; no ExpansionTile animation or arrow rotation.
        if (_showDetails)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              children: [
                for (final entry in supportMap.entries)
                  InfoRow(
                    label: _capabilityLabels(l10n)[entry.key] ?? entry.key,
                    value: entry.value ? l10n.supported : l10n.notSupported,
                  ),
              ],
            ),
          ),
      ],
    );
  }

  List<_DemoModule> _modules(
    OnyxCapabilities? capabilities,
    AppLocalizations l10n,
  ) {
    return <_DemoModule>[
      _DemoModule(
        icon: Icons.memory_outlined,
        title: AppLocalizations.of(context)!.moduleDeviceInfoTitle,
        subtitle: AppLocalizations.of(context)!.moduleDeviceInfoSubtitle,
        supported: capabilities?.isOnyxDevice,
        route: const DeviceRoute(),
      ),
      _DemoModule(
        icon: Icons.screenshot_monitor_outlined,
        title: AppLocalizations.of(context)!.moduleEpdTitle,
        subtitle: AppLocalizations.of(context)!.moduleEpdSubtitle,
        supported: capabilities?.supportsEpd,
        route: const EpdRoute(),
      ),
      _DemoModule(
        icon: Icons.light_mode_outlined,
        title: AppLocalizations.of(context)!.moduleFrontLightTitle,
        subtitle: AppLocalizations.of(context)!.moduleFrontLightSubtitle,
        supported: capabilities?.supportsFrontLight,
        route: const FrontLightRoute(),
      ),
      _DemoModule(
        icon: Icons.settings_outlined,
        title: AppLocalizations.of(context)!.moduleSystemTitle,
        subtitle: AppLocalizations.of(context)!.moduleSystemSubtitle,
        supported: capabilities?.isSystemLauncherInstalled,
        unsupportedHint: capabilities?.isOnyxDevice == true
            ? AppLocalizations.of(context)!.systemLauncherUnavailable
            : null,
        route: const SystemRoute(),
      ),
      _DemoModule(
        icon: Icons.book_outlined,
        title: AppLocalizations.of(context)!.moduleContentTitle,
        subtitle: AppLocalizations.of(context)!.moduleContentSubtitle,
        supported: capabilities?.isOnyxDevice,
        route: const ContentRoute(),
      ),
      _DemoModule(
        icon: Icons.tune_outlined,
        title: AppLocalizations.of(context)!.moduleEacTitle,
        subtitle: AppLocalizations.of(context)!.moduleEacSubtitle,
        supported: capabilities?.supportsEac,
        route: const EacRoute(),
      ),
      _DemoModule(
        icon: Icons.edit_outlined,
        title: AppLocalizations.of(context)!.modulePenTitle,
        subtitle: AppLocalizations.of(context)!.modulePenSubtitle,
        supported: capabilities?.supportsPen,
        route: const PenRoute(),
      ),
      _DemoModule(
        icon: Icons.public_outlined,
        title: AppLocalizations.of(context)!.moduleWebViewTitle,
        subtitle: AppLocalizations.of(context)!.moduleWebViewSubtitle,
        route: WebViewRoute(),
      ),
      _DemoModule(
        icon: Icons.battery_charging_full_outlined,
        title: AppLocalizations.of(context)!.modulePowerTitle,
        subtitle: AppLocalizations.of(context)!.modulePowerSubtitle,
        route: PowerRoute(),
      ),
      _DemoModule(
        icon: Icons.auto_awesome_outlined,
        title: AppLocalizations.of(context)!.moduleAdvancedTitle,
        subtitle: AppLocalizations.of(context)!.moduleAdvancedSubtitle,
        supported: capabilities?.isOnyxDevice,
        route: const AdvancedRoute(),
      ),
    ];
  }
}

class _CapabilityChip extends StatelessWidget {
  const _CapabilityChip({required this.capabilities});

  final OnyxCapabilities? capabilities;

  @override
  Widget build(BuildContext context) {
    final data = capabilities;
    if (data == null) return const SizedBox.shrink();
    final map = data.toSupportMap();
    final supported = map.values.where((value) => value).length;
    return Chip(
      label: Text(
        AppLocalizations.of(context)!
            .capabilitiesAvailable(supported, map.length),
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _DemoModule {
  const _DemoModule({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
    this.supported,
    this.unsupportedHint,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final GoRouteData route;
  final bool? supported;
  final String? unsupportedHint;
}

class _TipRow extends StatelessWidget {
  const _TipRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.supported,
    this.unsupportedHint,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool? supported;
  final String? unsupportedHint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSupported = supported ?? true;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: Icon(icon, color: isSupported ? null : theme.disabledColor),
        title: Text(title),
        subtitle: Text(
          isSupported
              ? subtitle
              : (unsupportedHint ??
                    AppLocalizations.of(context)!.moduleUnsupported),
        ),
        trailing: isSupported
            ? const Icon(Icons.chevron_right)
            : Chip(
                label: Text(AppLocalizations.of(context)!.unavailable),
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                visualDensity: VisualDensity.compact,
              ),
        onTap: isSupported ? onTap : null,
      ),
    );
  }
}
