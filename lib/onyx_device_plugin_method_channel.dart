import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'onyx_device_plugin_platform_interface.dart';

class MethodChannelOnyxDevicePlugin extends OnyxDevicePluginPlatform {
  @visibleForTesting
  final methodChannel = const MethodChannel('onyx_device_plugin');

  @override
  Future<T?> invokeMethod<T>(String method, [Map<String, Object?>? arguments]) {
    return methodChannel.invokeMethod<T>(method, arguments);
  }
}
