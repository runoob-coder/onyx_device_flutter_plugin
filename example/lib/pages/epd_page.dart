import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

import 'package:onyx_device_plugin/onyx_device_plugin.dart';

import '../widgets/common.dart';

class EpdPage extends StatefulWidget {
  const EpdPage({super.key});

  @override
  State<EpdPage> createState() => _EpdPageState();
}

class _EpdPageState extends State<EpdPage> {
  static const _plugin = OnyxDevicePlugin();

  OnyxRefreshMode _refreshMode = OnyxRefreshMode.normal;
  OnyxAppUpdateMode _appUpdateMode = OnyxAppUpdateMode.normal;
  bool _transientUpdate = false;
  int _gcInterval = 5;
  bool _highContrast = false;
  bool _ditherEnabled = false;
  double _displayBrightness = 50;
  double _displaySaturation = 50;
  int _counter = 0;
  OnyxEpdStatus? _epdStatus;
  OnyxScreenMetrics? _metrics;

  @override
  void initState() {
    super.initState();
    _loadRefreshMode();
    _loadHighContrast();
  }

  Future<void> _loadHighContrast() async {
    try {
      final enabled = await _plugin.epd.isHighContrastEnabled();
      if (!mounted) return;
      setState(() => _highContrast = enabled);
    } catch (_) {
      // Ignore on non-Onyx devices; keep defaults.
    }
  }

  Future<void> _loadRefreshMode() async {
    try {
      final mode = await _plugin.epd.getRefreshMode();
      if (!mounted) return;
      setState(() => _refreshMode = mode);
    } catch (_) {
      // Ignore on non-Onyx devices; keep defaults.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.moduleEpdTitle)),
      body: ListView(
        children: [
          FeatureCard(
            title: AppLocalizations.of(context)!.refreshTestArea,
            subtitle: AppLocalizations.of(context)!.refreshTestHint,
            children: [
              Center(
                child: Text(
                  '$_counter',
                  style: theme.textTheme.displayMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ButtonRow(
                children: [
                  ActionButton(
                    label: AppLocalizations.of(context)!.partialRefresh,
                    icon: Icons.flash_on_outlined,
                    dense: true,
                    onPressed: () async {
                      setState(() => _counter++);
                      await _plugin.epd.partialRefresh();
                      return null;
                    },
                  ),
                  ActionButton(
                    label: AppLocalizations.of(context)!.regalPartialRefresh,
                    icon: Icons.auto_awesome_outlined,
                    dense: true,
                    onPressed: () async {
                      setState(() => _counter++);
                      await _plugin.epd.partialRefresh(regal: true);
                      return null;
                    },
                  ),
                  ActionButton(
                    label: AppLocalizations.of(context)!.fullGc,
                    icon: Icons.settings_overscan_outlined,
                    dense: true,
                    onPressed: () async {
                      await _plugin.epd.fullRefresh();
                      return null;
                    },
                  ),
                ],
              ),
            ],
          ),
          FeatureCard(
            title: AppLocalizations.of(context)!.applyRefreshPreset,
            subtitle: l10n.currentMode(_refreshMode.nativeName),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: OnyxRefreshMode.values.map((mode) {
                  return ChoiceChip(
                    label: Text(mode.name),
                    selected: _refreshMode == mode,
                    onSelected: (_) async {
                      await _plugin.epd.setRefreshMode(mode);
                      if (!mounted) return;
                      setState(() => _refreshMode = mode);
                    },
                  );
                }).toList(),
              ),
            ],
          ),
          FeatureCard(
            title: AppLocalizations.of(context)!.applyAppScope,
            subtitle: AppLocalizations.of(context)!.appScopeHint,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: OnyxAppUpdateMode.values.map((mode) {
                  return ChoiceChip(
                    label: Text(mode.name),
                    selected: _appUpdateMode == mode,
                    onSelected: (_) async {
                      await _plugin.epd.setAppUpdateMode(mode);
                      if (!mounted) return;
                      setState(() => _appUpdateMode = mode);
                    },
                  );
                }).toList(),
              ),
            ],
          ),
          FeatureCard(
            title: AppLocalizations.of(context)!.refreshStrategy,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(AppLocalizations.of(context)!.gcIntervalHint),
                trailing: Text('$_gcInterval'),
                subtitle: Slider(
                  value: _gcInterval.toDouble().clamp(1, 20),
                  min: 1,
                  max: 20,
                  divisions: 19,
                  onChanged: (value) =>
                      setState(() => _gcInterval = value.round()),
                  onChangeEnd: (value) =>
                      _plugin.epd.setGcInterval(value.round()),
                ),
              ),
              SwitchRow(
                title: AppLocalizations.of(context)!.animationFastMode,
                description: AppLocalizations.of(context)!.animationFastHint,
                value: _appUpdateMode == OnyxAppUpdateMode.animationX,
                onChanged: (value) async {
                  await _plugin.epd.setAnimationMode(value);
                  if (!mounted) return;
                  setState(() {
                    _appUpdateMode = value
                        ? OnyxAppUpdateMode.animationX
                        : OnyxAppUpdateMode.normal;
                  });
                },
              ),
              SwitchRow(
                title: AppLocalizations.of(context)!.transientUpdate,
                description: AppLocalizations.of(context)!.transientUpdateHint,
                value: _transientUpdate,
                onChanged: (value) async {
                  await _plugin.epd.setTransientUpdate(value);
                  if (!mounted) return;
                  setState(() => _transientUpdate = value);
                },
              ),
              SwitchRow(
                title: AppLocalizations.of(context)!.globalHighContrast,
                description: AppLocalizations.of(context)!
                    .globalHighContrastHint,
                value: _highContrast,
                onChanged: (value) async {
                  await _plugin.epd.setHighContrastEnabled(value);
                  await _loadHighContrast();
                },
              ),
            ],
          ),
          FeatureCard(
            title: AppLocalizations.of(context)!.displayAdjustments,
            subtitle: AppLocalizations.of(context)!.displayAdjustmentsHint,
            children: [
              SwitchRow(
                title: AppLocalizations.of(context)!.dither,
                description: 'EpdController.enableDither',
                value: _ditherEnabled,
                onChanged: (value) async {
                  setState(() => _ditherEnabled = value);
                  await _plugin.epd.setDitherEnabled(value);
                },
              ),
              LabeledSlider(
                label: AppLocalizations.of(context)!.displayBrightness,
                value: _displayBrightness,
                max: 100,
                onChanged: (value) async {
                  setState(() => _displayBrightness = value);
                  await _plugin.epd.setDisplayBrightness(value.round());
                },
              ),
              LabeledSlider(
                label: AppLocalizations.of(context)!.displaySaturation,
                value: _displaySaturation,
                max: 100,
                onChanged: (value) async {
                  setState(() => _displaySaturation = value);
                  await _plugin.epd.setDisplaySaturation(value.round());
                },
              ),
              ButtonRow(
                children: [
                  ActionButton(
                    label: AppLocalizations.of(context)!.nightModeClear,
                    dense: true,
                    onPressed: () async {
                      await _plugin.epd.enableNightModeAndClear();
                      return null;
                    },
                  ),
                  ActionButton(
                    label: 'Regal+',
                    dense: true,
                    onPressed: () async {
                      await _plugin.epd.setUpRegalPlus();
                      return null;
                    },
                  ),
                ],
              ),
            ],
          ),
          FeatureCard(
            title: AppLocalizations.of(context)!.epdStatusSection,
            subtitle: AppLocalizations.of(context)!.epdStatusHint,
            children: [
              ActionButton(
                label: AppLocalizations.of(context)!.readStatus,
                dense: true,
                onPressed: () async {
                  final l10n = AppLocalizations.of(context)!;
                  final status = await _plugin.epd.getStatus();
                  final metrics = await _plugin.epd.getScreenMetrics();
                  if (!mounted) return null;
                  setState(() {
                    _epdStatus = status;
                    _metrics = metrics;
                  });
                  return l10n.readDone;
                },
              ),
              if (_epdStatus != null) ...[
                InfoRow(
                  label: AppLocalizations.of(context)!.regalSupport,
                  value: '${_epdStatus!.supportRegal}',
                ),
                InfoRow(
                  label: AppLocalizations.of(context)!.ctpPower,
                  value: '${_epdStatus!.ctpPowerOn}',
                ),
                InfoRow(
                  label: AppLocalizations.of(context)!.gcInterval,
                  value: '${_epdStatus!.gcInterval}',
                ),
              ],
              if (_metrics != null)
                InfoRow(
                  label: AppLocalizations.of(context)!.epdSize,
                  value:
                      '${_metrics!.epdWidth.toInt()}×'
                      '${_metrics!.epdHeight.toInt()}',
                ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
