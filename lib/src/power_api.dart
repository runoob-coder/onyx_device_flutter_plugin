import 'api_base.dart';

final class OnyxPowerApi extends OnyxApiBase {
  const OnyxPowerApi();

  /// Hold a WakeLock to keep the device awake during long tasks.
  ///
  /// A null [durationMs] holds the lock until [releaseWakeLock] is called.
  Future<void> acquireWakeLock(String tag, {int? durationMs}) {
    if (tag.trim().isEmpty) {
      throw ArgumentError.value(tag, 'tag', 'Must not be empty.');
    }
    if (durationMs != null && durationMs <= 0) {
      throw ArgumentError.value(
        durationMs,
        'durationMs',
        'Must be greater than zero.',
      );
    }
    final arguments = <String, Object?>{'tag': tag};
    if (durationMs != null) arguments['durationMs'] = durationMs;
    return invoke<void>('power.acquireWakeLock', arguments);
  }

  /// Release the WakeLock acquired through [acquireWakeLock].
  Future<void> releaseWakeLock() => invoke<void>('power.releaseWakeLock');

  /// Whether a WakeLock is held (native side reuses the same holder).
  Future<bool> isWakeLockHeld() async {
    return await invoke<bool>('power.isWakeLockHeld') ?? false;
  }

  /// Hold a WakeLock with no timeout.
  Future<void> acquireInfiniteWakeLock() =>
      invoke<void>('power.acquireInfiniteWakeLock');

  /// Force-release the WakeLock, ignoring the reference count.
  Future<void> forceReleaseWakeLock() =>
      invoke<void>('power.forceReleaseWakeLock');
}
