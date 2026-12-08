import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

import 'package:onyx_device_plugin/onyx_device_plugin.dart';

import '../widgets/common.dart';

/// Shows high-level SDK capabilities: hardware, network, front light, advanced EPD and screen saver.
class AdvancedPage extends StatefulWidget {
  const AdvancedPage({super.key});

  @override
  State<AdvancedPage> createState() => _AdvancedPageState();
}

class _AdvancedPageState extends State<AdvancedPage> {
  static const _plugin = OnyxDevicePlugin();

  OnyxHardwareStatus? _hardware;
  OnyxNetworkStatus? _network;
  OnyxFrontLightDetail? _frontLight;
  OnyxScreenSaverConfig? _screenSaver;
  OnyxUpdateMode? _systemMode;
  OnyxUpdateOption? _appOption;
  bool? _inversion;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait<Object?>([
        _plugin.device.getHardwareStatus(),
        _plugin.device.getNetworkStatus(),
        _plugin.frontLight.getDetail(),
        _plugin.screenResource.getScreenSaverConfig(),
        _plugin.epd.getSystemUpdateMode(),
        _plugin.epd.getAppRefreshMode(),
        _plugin.system.getInversion(),
      ]);
      if (!mounted) return;
      setState(() {
        _hardware = results[0] as OnyxHardwareStatus;
        _network = results[1] as OnyxNetworkStatus;
        _frontLight = results[2] as OnyxFrontLightDetail;
        _screenSaver = results[3] as OnyxScreenSaverConfig;
        _systemMode = results[4] as OnyxUpdateMode;
        _appOption = results[5] as OnyxUpdateOption;
        _inversion = results[6] as bool;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      DemoResultScope.report(
        context,
        AppLocalizations.of(context)!.readAdvancedFailed(e),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.moduleAdvancedTitle),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            tooltip: AppLocalizations.of(context)!.refresh,
          ),
        ],
      ),
      body: _loading && _hardware == null
          ? EinkLoadingText(AppLocalizations.of(context)!.readingAdvanced)
          : ListView(
              children: [
                if (_hardware != null) _hardwareCard(_hardware!),
                if (_network != null) _networkCard(_network!),
                if (_frontLight != null) _frontLightCard(_frontLight!),
                _epdCard(),
                _systemCard(),
                if (_screenSaver != null) _screenSaverCard(_screenSaver!),
                const SizedBox(height: 24),
              ],
            ),
    );
  }

  Widget _hardwareCard(OnyxHardwareStatus status) {
    return FeatureCard(
      title: AppLocalizations.of(context)!.hardwareSection,
      subtitle: AppLocalizations.of(context)!.hardwareHint,
      children: [
        InfoRow(
          label: AppLocalizations.of(context)!.wifiBluetooth,
          value: '${status.hasWifi} / ${status.hasBluetooth}',
        ),
        InfoRow(
          label: AppLocalizations.of(context)!.stylusSupport,
          value: status.activePenSupported.toString(),
        ),
        InfoRow(
          label: AppLocalizations.of(context)!.stylusBattery,
          value: '${status.activePenBatteryLevel}%',
        ),
        InfoRow(
          label: AppLocalizations.of(context)!.stylusHaptic,
          value:
              '${status.activePenHapticType} / ${status.activePenHapticStrength}',
        ),
        InfoRow(
          label: AppLocalizations.of(context)!.wirelessCharging,
          value:
              '${status.wirelessCharging} (${status.wirelessChargingBatteryLevel}%)',
        ),
        InfoRow(
          label: AppLocalizations.of(context)!.powerSave,
          value: status.powerSavedMode.toString(),
        ),
        InfoRow(
          label: AppLocalizations.of(context)!.tfUsbStorage,
          value: '${status.tfCard} / ${status.usbStorage}',
        ),
        InfoRow(
          label: AppLocalizations.of(context)!.ipAddress,
          value: status.ipAddress,
        ),
        InfoRow(
          label: AppLocalizations.of(context)!.shutdownTimeout,
          value: '${status.powerOffTimeout} / ${status.standbyTimeout}s',
        ),
      ],
    );
  }

  Widget _networkCard(OnyxNetworkStatus status) {
    return FeatureCard(
      title: AppLocalizations.of(context)!.networkSection,
      subtitle: AppLocalizations.of(context)!.networkHint,
      children: [
        InfoRow(
          label: AppLocalizations.of(context)!.networkConnected,
          value: status.connected.toString(),
        ),
        InfoRow(
          label: AppLocalizations.of(context)!.wifiConnected,
          value: status.wifiConnected.toString(),
        ),
        InfoRow(
          label: 'SSID / BSSID',
          value: '${status.ssid} / ${status.bssid}',
        ),
        InfoRow(label: 'MAC', value: status.macAddress),
        InfoRow(
          label: AppLocalizations.of(context)!.signalRate,
          value: '${status.signalLevel} / ${status.linkSpeedMbps}Mbps',
        ),
        ButtonRow(
          children: [
            ActionButton(
              label: AppLocalizations.of(context)!.enableWifi,
              dense: true,
              onPressed: () async {
                final l10n = AppLocalizations.of(context)!;
                await _plugin.device.setWifiEnabled(true);
                return l10n.wifiEnabledRequest;
              },
            ),
            ActionButton(
              label: AppLocalizations.of(context)!.disableWifi,
              dense: true,
              onPressed: () async {
                final l10n = AppLocalizations.of(context)!;
                await _plugin.device.setWifiEnabled(false);
                return l10n.wifiDisabledRequest;
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _frontLightCard(OnyxFrontLightDetail detail) {
    return FeatureCard(
      title: AppLocalizations.of(context)!.frontLightAdvanced,
      subtitle: AppLocalizations.of(context)!.frontLightAdvancedHint,
      children: [
        InfoRow(
          label: AppLocalizations.of(context)!.brightnessRange,
          value:
              '${detail.brightnessMinimum}-${detail.brightnessMaximum} / ${detail.brightness}',
        ),
        InfoRow(
          label: AppLocalizations.of(context)!.levelRange,
          value: '${detail.valueMin}-${detail.valueMax}',
        ),
        InfoRow(label: 'FL / CTM', value: '${detail.hasFl} / ${detail.hasCtm}'),
        InfoRow(
          label: AppLocalizations.of(context)!.warmCold,
          value: '${detail.warmLightOn} / ${detail.coldLightOn}',
        ),
        InfoRow(
          label: AppLocalizations.of(context)!.warmColdConfig,
          value: '${detail.warmConfigValue} / ${detail.coldConfigValue}',
        ),
        ButtonRow(
          children: [
            ActionButton(
              label: AppLocalizations.of(context)!.naturalLightPlus,
              dense: true,
              onPressed: () async {
                final l10n = AppLocalizations.of(context)!;
                final ok = await _plugin.frontLight.adjustBrightness(1);
                await _load();
                return ok ? l10n.increased : l10n.deviceRejected;
              },
            ),
            ActionButton(
              label: AppLocalizations.of(context)!.naturalLightMinus,
              dense: true,
              onPressed: () async {
                final l10n = AppLocalizations.of(context)!;
                final ok = await _plugin.frontLight.adjustBrightness(-1);
                await _load();
                return ok ? l10n.decreased : l10n.deviceRejected;
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _epdCard() {
    return FeatureCard(
      title: AppLocalizations.of(context)!.epdAdvanced,
      subtitle: AppLocalizations.of(context)!.systemAppMode(
        '${_systemMode?.nativeName ?? '-'} / ${_appOption?.nativeName ?? '-'}',
      ),
      children: [
        ButtonRow(
          children: [
            ActionButton(
              label: AppLocalizations.of(context)!.fastScheme,
              dense: true,
              onPressed: () async {
                final l10n = AppLocalizations.of(context)!;
                await _plugin.epd.useFastScheme();
                return l10n.applied;
              },
            ),
            ActionButton(
              label: AppLocalizations.of(context)!.gcRefresh,
              dense: true,
              onPressed: () async {
                final l10n = AppLocalizations.of(context)!;
                await _plugin.epd.gcRefresh();
                return l10n.refreshed;
              },
            ),
            ActionButton(
              label: AppLocalizations.of(context)!.regalGcRefresh,
              dense: true,
              onPressed: () async {
                final l10n = AppLocalizations.of(context)!;
                await _plugin.epd.gcRefresh(regal: true);
                return l10n.refreshed;
              },
            ),
            ActionButton(
              label: AppLocalizations.of(context)!.resetEpd,
              dense: true,
              onPressed: () async {
                final l10n = AppLocalizations.of(context)!;
                await _plugin.epd.resetEpd();
                return l10n.resetDone;
              },
            ),
            ActionButton(
              label: AppLocalizations.of(context)!.closePenStyle,
              dense: true,
              onPressed: () async {
                final l10n = AppLocalizations.of(context)!;
                await _plugin.epd.setPainterStyle(false);
                return l10n.closed;
              },
            ),
            ActionButton(
              label: AppLocalizations.of(context)!.resetUpdateList,
              dense: true,
              onPressed: () async {
                final l10n = AppLocalizations.of(context)!;
                await _plugin.epd.resetUpdListSize();
                return l10n.resetListDone;
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _systemCard() {
    final inversion = _inversion;
    return FeatureCard(
      title: AppLocalizations.of(context)!.systemCapabilities,
      children: [
        if (inversion != null)
          SwitchRow(
            title: AppLocalizations.of(context)!.systemInversion,
            description: AppLocalizations.of(context)!.systemInversionHint,
            value: inversion,
            onChanged: (value) async {
              await _plugin.system.setInversion(value);
              await _load();
            },
          ),
        ButtonRow(
          children: [
            ActionButton(
              label: AppLocalizations.of(context)!.checkFirmware,
              dense: true,
              onPressed: () async {
                final l10n = AppLocalizations.of(context)!;
                final info = await _plugin.device.checkFirmwareUpdate();
                return info.available
                    ? l10n.firmwareUpdateAvailable(info.fingerprint)
                    : l10n.noUpdate(info.fingerprint);
              },
            ),
            ActionButton(
              label: AppLocalizations.of(context)!.wifiLowPowerTimeout,
              dense: true,
              onPressed: () async {
                await _plugin.device.setLowWorkTimeout(
                  OnyxLowWorkType.wifi,
                  30000,
                );
                return '30000ms';
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _screenSaverCard(OnyxScreenSaverConfig config) {
    return FeatureCard(
      title: AppLocalizations.of(context)!.screenSaverConfig,
      subtitle: AppLocalizations.of(context)!.screenSaverConfigHint,
      children: [
        InfoRow(label: AppLocalizations.of(context)!.name, value: config.name),
        InfoRow(
          label: AppLocalizations.of(context)!.dirFormat,
          value: '${config.targetDir} / ${config.targetFormat}',
        ),
        InfoRow(
          label: AppLocalizations.of(context)!.startIndex,
          value: config.initialNumber.toString(),
        ),
        InfoRow(
          label: AppLocalizations.of(context)!.rotationAngle,
          value: config.picRotateDegrees.toString(),
        ),
        InfoRow(
          label: AppLocalizations.of(context)!.grayscale,
          value: config.convertToGrayScale.toString(),
        ),
        InfoRow(
          label: AppLocalizations.of(context)!.resolution,
          value:
              '${config.fullScreenPhysicalWidth}x${config.fullScreenPhysicalHeight}',
        ),
      ],
    );
  }
}
