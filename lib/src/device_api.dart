import 'api_base.dart';
import 'models.dart';

final class OnyxDeviceApi extends OnyxApiBase {
  const OnyxDeviceApi();

  Future<OnyxCapabilities> getCapabilities() async {
    final result = await invoke<Object?>('device.getCapabilities');
    return OnyxCapabilities.fromMap(onyxMap(result));
  }

  Future<OnyxDeviceInfo> getDeviceInfo() async {
    final result = await invoke<Object?>('device.getInfo');
    return OnyxDeviceInfo.fromMap(onyxMap(result));
  }

  Future<OnyxStorageInfo> getStorageInfo() async {
    final result = await invoke<Object?>('device.getStorageInfo');
    return OnyxStorageInfo.fromMap(onyxMap(result));
  }

  Future<String?> getFirmwareInfoJson() {
    return invoke<String>('device.getFirmwareInfo');
  }

  /// Read aggregated device state: serial, CPU ID, battery, screen state, orientation, etc.
  Future<OnyxDeviceStatus> getStatus() async {
    final result = await invoke<Object?>('device.getStatus');
    return OnyxDeviceStatus.fromMap(onyxMap(result));
  }

  /// Read an Onyx system property (key defined by firmware).
  Future<String> getSystemProperty(String key) async {
    return await invoke<String>('device.getSystemProperty', <String, Object?>{
          'key': key,
        }) ??
        '';
  }

  /// Hardware and active-pen state snapshot from `BaseDevice`.
  Future<OnyxHardwareStatus> getHardwareStatus() async {
    final result = await invoke<Object?>('device.getHardwareStatus');
    return OnyxHardwareStatus.fromMap(onyxMap(result));
  }

  /// Directory set recognized by the SDK.
  Future<OnyxEnvironmentPaths> getEnvironmentPaths() async {
    final result = await invoke<Object?>('device.getEnvironmentPaths');
    return OnyxEnvironmentPaths.fromMap(onyxMap(result));
  }

  /// Network/WiFi state; SSID may be empty without location permission.
  Future<OnyxNetworkStatus> getNetworkStatus() async {
    final result = await invoke<Object?>('device.getNetworkStatus');
    return OnyxNetworkStatus.fromMap(onyxMap(result));
  }

  Future<void> setWifiEnabled(bool enabled) {
    return invoke<void>('device.setWifiEnabled', <String, Object?>{
      'enabled': enabled,
    });
  }

  Future<void> toggleWifi() => invoke<void>('device.toggleWifi');

  /// Set the low-power timeout (ms) for WiFi/Bluetooth/audio.
  Future<void> setLowWorkTimeout(OnyxLowWorkType type, int timeoutMs) {
    if (timeoutMs < 0) {
      throw ArgumentError.value(
        timeoutMs,
        'timeoutMs',
        'Must not be negative.',
      );
    }
    return invoke<void>('device.setLowWorkTimeout', <String, Object?>{
      'type': type.nativeName,
      'timeoutMs': timeoutMs,
    });
  }

  Future<void> setStandbyByPowerButton(bool enabled) {
    return invoke<void>('device.setStandbyByPowerButton', <String, Object?>{
      'enabled': enabled,
    });
  }

  /// Read an Onyx system setting (usually needs a system signature).
  Future<String> getSystemConfig(String key) async {
    return await invoke<String>('device.getSystemConfig', <String, Object?>{
          'key': key,
        }) ??
        '';
  }

  /// Write an Onyx system setting (usually needs a system signature).
  Future<void> setSystemConfig(String key, String value) {
    return invoke<void>('device.setSystemConfig', <String, Object?>{
      'key': key,
      'value': value,
    });
  }

  Future<void> setPowerOffTimeout(int seconds) {
    return invoke<void>('device.setPowerOffTimeout', <String, Object?>{
      'seconds': seconds,
    });
  }

  Future<void> setStandbyTimeout(int seconds) {
    return invoke<void>('device.setStandbyTimeout', <String, Object?>{
      'seconds': seconds,
    });
  }

  /// Put the device to sleep. Demo only; normal apps lack permission.
  Future<void> goToSleep() => invoke<void>('device.goToSleep');

  /// Check online for new firmware without installing it; OTA request from the base SDK.
  Future<OnyxFirmwareUpdateInfo> checkFirmwareUpdate() async {
    final result = await invoke<Object?>('device.checkFirmwareUpdate');
    return OnyxFirmwareUpdateInfo.fromMap(onyxMap(result));
  }
}
