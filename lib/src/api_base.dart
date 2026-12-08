import '../onyx_device_plugin_platform_interface.dart';

abstract base class OnyxApiBase {
  const OnyxApiBase();

  Future<T?> invoke<T>(String method, [Map<String, Object?>? arguments]) {
    return OnyxDevicePluginPlatform.instance.invokeMethod<T>(method, arguments);
  }
}
