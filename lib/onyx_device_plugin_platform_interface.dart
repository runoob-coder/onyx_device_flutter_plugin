import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'onyx_device_plugin_method_channel.dart';

abstract class OnyxDevicePluginPlatform extends PlatformInterface {
  OnyxDevicePluginPlatform() : super(token: _token);

  static final Object _token = Object();

  static OnyxDevicePluginPlatform _instance = MethodChannelOnyxDevicePlugin();

  static OnyxDevicePluginPlatform get instance => _instance;

  static set instance(OnyxDevicePluginPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<T?> invokeMethod<T>(String method, [Map<String, Object?>? arguments]) {
    throw UnimplementedError('$method has not been implemented.');
  }

  Future<String?> getPlatformVersion() {
    return invokeMethod<String>('getPlatformVersion');
  }
}
