import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

import 'package:onyx_device_plugin/onyx_device_plugin.dart';

import '../widgets/common.dart';

class FrontLightPage extends StatefulWidget {
  const FrontLightPage({super.key});

  @override
  State<FrontLightPage> createState() => _FrontLightPageState();
}

class _FrontLightPageState extends State<FrontLightPage> {
  static const _plugin = OnyxDevicePlugin();

  OnyxFrontLightState? _state;
  bool _loading = true;
  bool _canWriteSettings = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final state = await _plugin.frontLight.getState();
      final canWrite = await _plugin.frontLight.canWriteSystemSettings();
      if (!mounted) return;
      setState(() {
        _state = state;
        _canWriteSettings = canWrite;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      DemoResultScope.report(
        context,
        AppLocalizations.of(context)!.readFrontLightFailed(e),
        isError: true,
      );
    }
  }

  Future<void> _setValue(OnyxLightChannel channel, double value) async {
    await _plugin.frontLight.setValue(channel, value.round());
    await _refreshValues();
  }

  Future<void> _refreshValues() async {
    final state = await _plugin.frontLight.getState();
    if (!mounted) return;
    setState(() => _state = state);
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.moduleFrontLightTitle),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            tooltip: AppLocalizations.of(context)!.refresh,
          ),
        ],
      ),
      body: _loading && state == null
          ? EinkLoadingText(AppLocalizations.of(context)!.readingFrontLight)
          : state == null
          ? UnsupportedNotice(
              reason: AppLocalizations.of(context)!.frontLightUnreadable,
            )
          : ListView(
              children: [
                FeatureCard(
                  title: AppLocalizations.of(context)!.frontLightType,
                  trailing: Text(switch (state.type) {
                    OnyxBrightnessType.frontLight => AppLocalizations.of(
                      context,
                    )!.singleFrontLight,
                    OnyxBrightnessType.warmAndCold => AppLocalizations.of(
                      context,
                    )!.warmColdDual,
                    OnyxBrightnessType.ctm => AppLocalizations.of(
                      context,
                    )!.ctmMaster,
                    OnyxBrightnessType.none => AppLocalizations.of(
                      context,
                    )!.unsupported,
                  }),
                  children: [
                    if (!_canWriteSettings)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          AppLocalizations.of(context)!.noWritePermission,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    if (!_canWriteSettings)
                      ActionButton(
                        label: AppLocalizations.of(context)!
                            .grantWritePermission,
                        icon: Icons.lock_open_outlined,
                        dense: true,
                        onPressed: () async {
                          final l10n = AppLocalizations.of(context)!;
                          await _plugin.frontLight
                              .openWriteSettingsPermission();
                          return l10n.allowInSystemSettings;
                        },
                      ),
                  ],
                ),
                for (final channel in state.channels)
                  _ChannelCard(
                    channel: channel,
                    onChanged: (value) => _setValue(channel.channel, value),
                    onToggle: () async {
                      await _plugin.frontLight.toggle(channel.channel);
                      await _refreshValues();
                    },
                  ),
                FeatureCard(
                  title: AppLocalizations.of(context)!.systemBrightnessPanel,
                  subtitle: AppLocalizations.of(context)!
                      .systemBrightnessPanelHint,
                  children: [
                    ActionButton(
                      label: AppLocalizations.of(context)!
                          .openSystemBrightnessPanel,
                      icon: Icons.tune_outlined,
                      dense: true,
                      onPressed: () async {
                        await _plugin.frontLight.showSystemPanel();
                        return null;
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}

class _ChannelCard extends StatelessWidget {
  const _ChannelCard({
    required this.channel,
    required this.onChanged,
    required this.onToggle,
  });

  final OnyxLightValue channel;
  final ValueChanged<double> onChanged;
  final Future<void> Function() onToggle;

  String _title(AppLocalizations l10n) => switch (channel.channel) {
    OnyxLightChannel.frontLight => l10n.frontLightBrightness,
    OnyxLightChannel.warm => l10n.warmLight,
    OnyxLightChannel.cold => l10n.coldLight,
    OnyxLightChannel.ctmBrightness => l10n.ctmBrightness,
    OnyxLightChannel.ctmTemperature => l10n.ctmTemperature,
  };

  @override
  Widget build(BuildContext context) {
    return FeatureCard(
      title: _title(AppLocalizations.of(context)!),
      trailing: IconButton(
        onPressed: onToggle,
        icon: Icon(channel.isOn ? Icons.lightbulb : Icons.lightbulb_outline),
        tooltip: channel.isOn
            ? AppLocalizations.of(context)!.turnOff
            : AppLocalizations.of(context)!.turnOn,
      ),
      children: [
        LabeledSlider(
          label: _title(AppLocalizations.of(context)!),
          value: channel.value.toDouble(),
          max: channel.max.toDouble(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
