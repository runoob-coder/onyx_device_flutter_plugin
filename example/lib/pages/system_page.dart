import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

import 'package:onyx_device_plugin/onyx_device_plugin.dart';

import '../widgets/common.dart';

class SystemPage extends StatefulWidget {
  const SystemPage({super.key});

  @override
  State<SystemPage> createState() => _SystemPageState();
}

class _SystemPageState extends State<SystemPage> {
  static const _plugin = OnyxDevicePlugin();

  OnyxCapabilities? _capabilities;
  bool _fullScreen = false;
  int _rotation = 0;
  bool _threePointGesture = false;
  final _optimizePackageController = TextEditingController();
  final _storagePathController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _optimizePackageController.dispose();
    _storagePathController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final capabilities = await _plugin.device.getCapabilities();
      final fullScreen = await _plugin.system.isFullScreen();
      final rotation = await _plugin.system.getRotation();
      if (!mounted) return;
      setState(() {
        _capabilities = capabilities;
        _fullScreen = fullScreen;
        _rotation = rotation;
      });
    } catch (_) {
      // Ignore on non-Onyx devices or without an attached Activity; keep defaults.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.moduleSystemTitle),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            tooltip: AppLocalizations.of(context)!.refresh,
          ),
        ],
      ),
      body: ListView(
        children: [
          FeatureCard(
            title: AppLocalizations.of(context)!.fullScreen,
            subtitle: AppLocalizations.of(context)!.fullScreenHint,
            trailing: EinkSwitch(
              value: _fullScreen,
              onChanged: (value) async {
                await _plugin.system.setFullScreen(value);
                if (!mounted) return;
                setState(() => _fullScreen = value);
              },
            ),
          ),
          FeatureCard(
            title: AppLocalizations.of(context)!.systemSettings,
            subtitle: AppLocalizations.of(context)!.systemSettingsHint,
            children: [
              if (_capabilities?.isSettingsComponentAvailable == false)
                UnsupportedNotice(reason: l10n.noSystemSettingsComponent)
              else
                ButtonRow(
                  children: [
                    ActionButton(
                      label: AppLocalizations.of(context)!.networkSettings,
                      icon: Icons.wifi_outlined,
                      dense: true,
                      onPressed: () async {
                        await _plugin.system.openSetting(
                          OnyxSettingPage.network,
                        );
                        return null;
                      },
                    ),
                    ActionButton(
                      label: AppLocalizations.of(context)!.dateTime,
                      icon: Icons.schedule_outlined,
                      dense: true,
                      onPressed: () async {
                        await _plugin.system.openSetting(
                          OnyxSettingPage.dateTime,
                        );
                        return null;
                      },
                    ),
                  ],
                ),
            ],
          ),
          FeatureCard(
            title: AppLocalizations.of(context)!.onyxLauncherModules,
            subtitle: AppLocalizations.of(context)!.launcherModulesHint,
            children: [
              if (_capabilities?.isSystemLauncherInstalled == false)
                UnsupportedNotice(reason: l10n.noLauncherNotice)
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: OnyxSystemModule.values.map((module) {
                    return ActionButton(
                      label: module.name,
                      dense: true,
                      onPressed: () async {
                        await _plugin.system.openModule(module);
                        return null;
                      },
                    );
                  }).toList(),
                ),
            ],
          ),
          FeatureCard(
            title: AppLocalizations.of(context)!.openStorageDir,
            subtitle: AppLocalizations.of(context)!.openStorageHint,
            children: [
              LabeledField(
                label: AppLocalizations.of(context)!.directoryPath,
                controller: _storagePathController,
              ),
              const SizedBox(height: 8),
              ActionButton(
                label: AppLocalizations.of(context)!.open,
                dense: true,
                onPressed: () async {
                  await _plugin.system.openModule(
                    OnyxSystemModule.storage,
                    path: _storagePathController.text.trim(),
                  );
                  return null;
                },
              ),
            ],
          ),
          FeatureCard(
            title: AppLocalizations.of(context)!.systemBroadcast,
            subtitle: AppLocalizations.of(context)!.systemBroadcastHint,
            children: [
              SwitchRow(
                title: AppLocalizations.of(context)!.threeFingerGesture,
                description: 'sendThreePointGestureEnabledBroadcast',
                value: _threePointGesture,
                onChanged: (value) async {
                  setState(() => _threePointGesture = value);
                  await _plugin.system.setThreePointGestureEnabled(value);
                },
              ),
              ButtonRow(
                children: [
                  ActionButton(
                    label: AppLocalizations.of(context)!.noteSplitScreen,
                    dense: true,
                    onPressed: () async {
                      await _plugin.system.sendNoteSplitScreenState(true);
                      return null;
                    },
                  ),
                  ActionButton(
                    label: AppLocalizations.of(context)!.refreshLibrary,
                    dense: true,
                    onPressed: () async {
                      await _plugin.system.sendRefreshLibraryBroadcast(
                        force: true,
                      );
                      return null;
                    },
                  ),
                  ActionButton(
                    label: AppLocalizations.of(context)!.requestKcb,
                    dense: true,
                    onPressed: () async {
                      await _plugin.system.requestNoteKcbData();
                      return null;
                    },
                  ),
                ],
              ),
            ],
          ),
          FeatureCard(
            title: AppLocalizations.of(context)!.noteSubPage,
            subtitle: AppLocalizations.of(context)!.noteSubPageHint,
            children: [
              if (_capabilities?.isSystemLauncherInstalled == false)
                UnsupportedNotice(
                  reason: AppLocalizations.of(context)!.needsLauncher,
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: OnyxNoteRoute.values.map((route) {
                    return ActionButton(
                      label: route.name,
                      dense: true,
                      onPressed: () async {
                        await _plugin.system.openModule(
                          OnyxSystemModule.note,
                          noteRoute: route,
                        );
                        return null;
                      },
                    );
                  }).toList(),
                ),
            ],
          ),
          FeatureCard(
            title: AppLocalizations.of(context)!.screenRotation,
            subtitle: l10n.appRotation(_rotation),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: const [0, 90, 180, 270].map((degrees) {
                  return ActionButton(
                    label: l10n.rotationApp(degrees),
                    dense: true,
                    onPressed: () async {
                      await _plugin.system.setRotation(degrees);
                      if (!mounted) return null;
                      setState(() => _rotation = degrees);
                      return null;
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: const [0, 90, 180, 270].map((degrees) {
                  return ActionButton(
                    label: l10n.rotationSystem(degrees),
                    dense: true,
                    onPressed: () async {
                      await _plugin.system.setRotation(
                        degrees,
                        affectSystem: true,
                      );
                      if (!mounted) return null;
                      setState(() => _rotation = degrees);
                      return null;
                    },
                  );
                }).toList(),
              ),
            ],
          ),
          FeatureCard(
            title: AppLocalizations.of(context)!.appOptimizeBroadcast,
            subtitle: AppLocalizations.of(context)!.appOptimizeHint,
            children: [
              LabeledField(
                label: AppLocalizations.of(context)!.targetPackage,
                controller: _optimizePackageController,
                hint: 'com.example.app',
              ),
              const SizedBox(height: 8),
              ButtonRow(
                children: [
                  ActionButton(
                    label: AppLocalizations.of(context)!
                        .enableFullScreenOptimize,
                    dense: true,
                    onPressed: () async {
                      final l10n = AppLocalizations.of(context)!;
                      await _plugin.system.setAppOptimize(
                        packageName: _optimizePackageController.text,
                        fullScreen: true,
                      );
                      return l10n.broadcastSent;
                    },
                  ),
                  ActionButton(
                    label: AppLocalizations.of(context)!
                        .disableFullScreenOptimize,
                    dense: true,
                    onPressed: () async {
                      final l10n = AppLocalizations.of(context)!;
                      await _plugin.system.setAppOptimize(
                        packageName: _optimizePackageController.text,
                        fullScreen: false,
                      );
                      return l10n.broadcastSent;
                    },
                  ),
                ],
              ),
            ],
          ),
          FeatureCard(
            title: AppLocalizations.of(context)!.systemStatusControl,
            subtitle: AppLocalizations.of(context)!.systemStatusControlHint,
            children: [
              ButtonRow(
                children: [
                  ActionButton(
                    label: AppLocalizations.of(context)!.hideStatusBar,
                    dense: true,
                    onPressed: () async {
                      await _plugin.system.setStatusBarEnabled(false);
                      return null;
                    },
                  ),
                  ActionButton(
                    label: AppLocalizations.of(context)!.showStatusBar,
                    dense: true,
                    onPressed: () async {
                      await _plugin.system.setStatusBarEnabled(true);
                      return null;
                    },
                  ),
                  ActionButton(
                    label: AppLocalizations.of(context)!.volumePanel,
                    dense: true,
                    onPressed: () async {
                      await _plugin.system.showVolumePanel();
                      return null;
                    },
                  ),
                  ActionButton(
                    label: AppLocalizations.of(context)!.followSystemRotation,
                    dense: true,
                    onPressed: () async {
                      await _plugin.system.followSystemRotation(0);
                      return null;
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
