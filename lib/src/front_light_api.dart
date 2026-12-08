import 'api_base.dart';
import 'models.dart';

final class OnyxFrontLightApi extends OnyxApiBase {
  const OnyxFrontLightApi();

  Future<OnyxFrontLightState> getState() async {
    final result = await invoke<Object?>('frontLight.getState');
    return OnyxFrontLightState.fromMap(onyxMap(result));
  }

  Future<void> setValue(OnyxLightChannel channel, int value) {
    if (value < 0) {
      throw ArgumentError.value(value, 'value', 'Must not be negative.');
    }
    return invoke<void>('frontLight.setValue', <String, Object?>{
      'channel': channel.nativeName,
      'value': value,
    });
  }

  Future<void> toggle(OnyxLightChannel channel) {
    return invoke<void>('frontLight.toggle', <String, Object?>{
      'channel': channel.nativeName,
    });
  }

  Future<void> showSystemPanel() => invoke<void>('frontLight.showPanel');

  Future<bool> canWriteSystemSettings() async {
    return await invoke<bool>('frontLight.canWriteSettings') ?? false;
  }

  Future<void> openWriteSettingsPermission() {
    return invoke<void>('frontLight.openWriteSettingsPermission');
  }

  /// Read a channel low-level level table, raw value and type.
  Future<OnyxLightChannelDetail> getChannelDetail(
    OnyxLightChannel channel,
  ) async {
    final result = await invoke<Object?>(
      'frontLight.getChannelDetail',
      <String, Object?>{'channel': channel.nativeName},
    );
    return OnyxLightChannelDetail.fromMap(onyxMap(result));
  }

  /// Write a raw brightness value (unlike level-based [setValue]).
  Future<bool> setChannelValue(OnyxLightChannel channel, int value) async {
    return await invoke<bool>('frontLight.setChannelValue', <String, Object?>{
          'channel': channel.nativeName,
          'value': value,
        }) ??
        false;
  }

  /// Turn a front-light channel on or off.
  Future<bool> setChannelPower(
    OnyxLightChannel channel, {
    required bool on,
  }) async {
    return await invoke<bool>('frontLight.setChannelPower', <String, Object?>{
          'channel': channel.nativeName,
          'on': on,
        }) ??
        false;
  }

  /// High-level `FrontLightController` snapshot: range, FL/CTM support and warm/cool values.
  Future<OnyxFrontLightDetail> getDetail() async {
    final result = await invoke<Object?>('frontLight.getDetail');
    return OnyxFrontLightDetail.fromMap(onyxMap(result));
  }

  /// Natural-light brightness (firmware-mapped, distinct from channel levels).
  Future<bool> setNaturalBrightness(int value) async {
    return await invoke<bool>(
          'frontLight.setNaturalBrightness',
          <String, Object?>{'value': value},
        ) ??
        false;
  }

  /// Change brightness by firmware steps; a negative [delta] lowers it.
  Future<bool> adjustBrightness(int delta) async {
    return await invoke<bool>('frontLight.adjustBrightness', <String, Object?>{
          'delta': delta,
        }) ??
        false;
  }

  Future<bool> setWarmLightDeviceValue(int value) async {
    return await invoke<bool>(
          'frontLight.setWarmLightDeviceValue',
          <String, Object?>{'value': value},
        ) ??
        false;
  }

  Future<bool> setColdLightDeviceValue(int value) async {
    return await invoke<bool>(
          'frontLight.setColdLightDeviceValue',
          <String, Object?>{'value': value},
        ) ??
        false;
  }

  Future<bool> setWarmLightPower(bool on) async {
    return await invoke<bool>('frontLight.setWarmLightPower', <String, Object?>{
          'on': on,
        }) ??
        false;
  }

  Future<bool> setColdLightPower(bool on) async {
    return await invoke<bool>('frontLight.setColdLightPower', <String, Object?>{
          'on': on,
        }) ??
        false;
  }

  Future<bool> turnOn() async {
    return await invoke<bool>('frontLight.turnOn') ?? false;
  }

  Future<bool> turnOff() async {
    return await invoke<bool>('frontLight.turnOff') ?? false;
  }
}
