import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

import 'package:onyx_device_plugin/onyx_device_plugin.dart';

import '../widgets/common.dart';

/// Demo of WakeLock and the Onyx screen-saver (Daydream) service.
class PowerPage extends StatefulWidget {
  const PowerPage({super.key});

  @override
  State<PowerPage> createState() => _PowerPageState();
}

class _PowerPageState extends State<PowerPage> {
  static const _plugin = OnyxDevicePlugin();

  bool _wakeLockHeld = false;
  final String _lastAction = '';

  @override
  void initState() {
    super.initState();
    _refreshWakeLockState();
  }

  Future<void> _refreshWakeLockState() async {
    final held = await _plugin.power.isWakeLockHeld();
    if (!mounted) return;
    setState(() => _wakeLockHeld = held);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.modulePowerTitle),
      ),
      body: ListView(
        children: [
          FeatureCard(
            title: 'WakeLock',
            subtitle: AppLocalizations.of(context)!.wakeLockHint,
            children: [
              SwitchRow(
                title: AppLocalizations.of(context)!.holdWakeLock,
                description: AppLocalizations.of(context)!.releaseImmediately,
                value: _wakeLockHeld,
                onChanged: (value) async {
                  if (value) {
                    await _plugin.power.acquireWakeLock('onyx_demo');
                  } else {
                    await _plugin.power.releaseWakeLock();
                  }
                  await _refreshWakeLockState();
                },
              ),
              const SizedBox(height: 8),
              ButtonRow(
                children: [
                  ActionButton(
                    label: l10n.wakeLockTimed(5),
                    icon: Icons.timer_outlined,
                    dense: true,
                    onPressed: () async {
                      await _plugin.power.acquireWakeLock(
                        'onyx_demo_timed',
                        durationMs: 5000,
                      );
                      return l10n.wakeLockHeld(5);
                    },
                  ),
                  ActionButton(
                    label: AppLocalizations.of(context)!.unlimited,
                    dense: true,
                    onPressed: () async {
                      await _plugin.power.acquireInfiniteWakeLock();
                      await _refreshWakeLockState();
                      return null;
                    },
                  ),
                  ActionButton(
                    label: AppLocalizations.of(context)!.forceRelease,
                    dense: true,
                    onPressed: () async {
                      await _plugin.power.forceReleaseWakeLock();
                      await _refreshWakeLockState();
                      return null;
                    },
                  ),
                ],
              ),
            ],
          ),
          FeatureCard(
            title: AppLocalizations.of(context)!.dreamService,
            subtitle: AppLocalizations.of(context)!.dreamServiceHint,
            children: [Text(l10n.dreamInstructions)],
          ),
          if (_lastAction.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_lastAction),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
