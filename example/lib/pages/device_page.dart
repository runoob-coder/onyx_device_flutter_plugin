import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

import 'package:onyx_device_plugin/onyx_device_plugin.dart';

import '../widgets/common.dart';

class DevicePage extends StatefulWidget {
  const DevicePage({super.key});

  @override
  State<DevicePage> createState() => _DevicePageState();
}

class _DevicePageState extends State<DevicePage> {
  static const _plugin = OnyxDevicePlugin();

  OnyxDeviceInfo? _deviceInfo;
  OnyxStorageInfo? _storageInfo;
  String? _firmwareInfo;
  OnyxDeviceStatus? _deviceStatus;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final deviceInfo = await _plugin.device.getDeviceInfo();
      final storageInfo = await _plugin.device.getStorageInfo();
      if (!mounted) return;
      setState(() {
        _deviceInfo = deviceInfo;
        _storageInfo = storageInfo;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      DemoResultScope.report(
        context,
        AppLocalizations.of(context)!.readDeviceInfoFailed(e),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.moduleDeviceInfoTitle),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            tooltip: AppLocalizations.of(context)!.refresh,
          ),
        ],
      ),
      body: _loading && _deviceInfo == null
          ? EinkLoadingText(AppLocalizations.of(context)!.readingDeviceInfo)
          : ListView(
              children: [
                FeatureCard(
                  title: AppLocalizations.of(context)!.deviceSection,
                  children: [
                    if (_deviceInfo != null) ...[
                      InfoRow(
                        label: AppLocalizations.of(context)!.brand,
                        value: _deviceInfo!.brand,
                      ),
                      InfoRow(
                        label: AppLocalizations.of(context)!.manufacturer,
                        value: _deviceInfo!.manufacturer,
                      ),
                      InfoRow(
                        label: AppLocalizations.of(context)!.model,
                        value: _deviceInfo!.model,
                      ),
                      InfoRow(
                        label: AppLocalizations.of(context)!.deviceCodename,
                        value: _deviceInfo!.device,
                      ),
                      InfoRow(
                        label: AppLocalizations.of(context)!.product,
                        value: _deviceInfo!.product,
                      ),
                      InfoRow(
                        label: AppLocalizations.of(context)!.osVersion,
                        value:
                            'Android ${_deviceInfo!.androidRelease} (API ${_deviceInfo!.sdkInt})',
                      ),
                      InfoRow(
                        label: AppLocalizations.of(context)!.appPackage,
                        value: _deviceInfo!.packageName,
                      ),
                    ],
                  ],
                ),
                FeatureCard(
                  title: AppLocalizations.of(context)!.storageSection,
                  children: [
                    if (_storageInfo != null) ...[
                      InfoRow(
                        label: AppLocalizations.of(context)!.externalStorage,
                        value: _storageInfo!.externalStoragePath,
                      ),
                      InfoRow(
                        label: AppLocalizations.of(context)!.storageState,
                        value: _storageInfo!.externalStorageState,
                      ),
                      InfoRow(
                        label: AppLocalizations.of(context)!.sdCardPath,
                        value: _storageInfo!.removableSdCardPath,
                      ),
                    ],
                  ],
                ),
                FeatureCard(
                  title: AppLocalizations.of(context)!.firmwareSection,
                  subtitle: l10n.firmwareHint,
                  children: [
                    if (_firmwareInfo != null)
                      SelectableText(
                        _firmwareInfo!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    const SizedBox(height: 8),
                    ActionButton(
                      label: AppLocalizations.of(context)!.readFirmwareInfo,
                      icon: Icons.system_update_alt_outlined,
                      dense: true,
                      onPressed: () async {
                        final l10n = AppLocalizations.of(context)!;
                        final info = await _plugin.device.getFirmwareInfoJson();
                        if (!mounted) return null;
                        setState(() => _firmwareInfo = info ?? l10n.noData);
                        return info == null ? l10n.noData : l10n.readSuccess;
                      },
                    ),
                  ],
                ),
                FeatureCard(
                  title: AppLocalizations.of(context)!.deviceStatusSection,
                  subtitle: AppLocalizations.of(context)!.deviceStatusHint,
                  children: [
                    ActionButton(
                      label: AppLocalizations.of(context)!.read,
                      dense: true,
                      onPressed: () async {
                        final l10n = AppLocalizations.of(context)!;
                        final status = await _plugin.device.getStatus();
                        if (!mounted) return null;
                        setState(() => _deviceStatus = status);
                        return l10n.readDone;
                      },
                    ),
                    if (_deviceStatus != null) ...[
                      InfoRow(
                        label: AppLocalizations.of(context)!.serialNumber,
                        value: _deviceStatus!.serial,
                      ),
                      InfoRow(label: 'CPU ID', value: _deviceStatus!.cpuId),
                      InfoRow(
                        label: AppLocalizations.of(context)!.batteryLevel,
                        value: '${_deviceStatus!.batteryPercent}%',
                      ),
                      InfoRow(
                        label: AppLocalizations.of(context)!.interacting,
                        value: '${_deviceStatus!.isInteractive}',
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}
