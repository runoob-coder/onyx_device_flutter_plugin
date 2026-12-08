import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

import 'package:onyx_device_plugin/onyx_device_plugin.dart';

import '../widgets/common.dart';

class EacPage extends StatefulWidget {
  const EacPage({super.key});

  @override
  State<EacPage> createState() => _EacPageState();
}

class _EacPageState extends State<EacPage> {
  static const _plugin = OnyxDevicePlugin();

  OnyxEacStatus? _status;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final status = await _plugin.eac.getStatus();
      if (!mounted) return;
      setState(() {
        _status = status;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      DemoResultScope.report(
        context,
        AppLocalizations.of(context)!.readEacFailed(e),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final status = _status;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.moduleEacTitle),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            tooltip: AppLocalizations.of(context)!.refresh,
          ),
        ],
      ),
      body: _loading && status == null
          ? EinkLoadingText(l10n.readingEac)
          : status == null
          ? UnsupportedNotice(reason: l10n.eacUnreadable)
          : ListView(
              children: [
                FeatureCard(
                  title: AppLocalizations.of(context)!.eacConfig,
                  subtitle: AppLocalizations.of(context)!.eacConfigHint,
                  children: [
                    SwitchRow(
                      title: AppLocalizations.of(context)!.supportEac,
                      description: AppLocalizations.of(context)!.supportEacHint,
                      value: status.supported,
                      onChanged: (value) async {
                        await _plugin.eac.setSupported(value);
                        await _reload();
                      },
                    ),
                    SwitchRow(
                      title: AppLocalizations.of(context)!.enableEac,
                      description: AppLocalizations.of(context)!.enableEacHint,
                      value: status.enabled,
                      onChanged: (value) async {
                        await _plugin.eac.setEnabled(value);
                        await _reload();
                      },
                    ),
                    SwitchRow(
                      title: AppLocalizations.of(context)!.eacRefreshConfig,
                      description: AppLocalizations.of(context)!
                          .eacRefreshConfigHint,
                      value: status.refreshConfigEnabled,
                      onChanged: (value) async {
                        await _plugin.eac.setRefreshConfigEnabled(value);
                        await _reload();
                      },
                    ),
                    SwitchRow(
                      title: l10n.followSystemRotationEac,
                      description: AppLocalizations.of(context)!
                          .followSystemRotationEacHint,
                      value: status.followSystemRotation,
                      onChanged: (value) async {
                        await _plugin.eac.setFollowSystemRotation(value);
                        await _reload();
                      },
                    ),
                  ],
                ),
                FeatureCard(
                  title: AppLocalizations.of(context)!.readOnlyState,
                  children: [
                    InfoRow(
                      label: 'HookEpdc',
                      value: status.hookEpdc
                          ? AppLocalizations.of(context)!.enabled
                          : AppLocalizations.of(context)!.disabled,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }

  Future<void> _reload() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    await _load();
  }
}
