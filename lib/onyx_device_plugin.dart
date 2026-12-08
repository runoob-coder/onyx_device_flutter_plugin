import 'onyx_device_plugin_platform_interface.dart';
import 'src/content_api.dart';
import 'src/device_api.dart';
import 'src/eac_api.dart';
import 'src/epd_api.dart';
import 'src/front_light_api.dart';
import 'src/power_api.dart';
import 'src/system_api.dart';

export 'src/content_api.dart';
export 'src/device_api.dart';
export 'src/eac_api.dart';
export 'src/epd_api.dart';
export 'src/front_light_api.dart';
export 'src/models.dart';
export 'src/onyx_web_view.dart';
export 'src/pen_view.dart';
export 'src/power_api.dart';
export 'src/system_api.dart';

class OnyxDevicePlugin {
  const OnyxDevicePlugin();

  OnyxDeviceApi get device => const OnyxDeviceApi();
  OnyxEpdApi get epd => const OnyxEpdApi();
  OnyxFrontLightApi get frontLight => const OnyxFrontLightApi();
  OnyxSystemApi get system => const OnyxSystemApi();
  OnyxDictionaryApi get dictionary => const OnyxDictionaryApi();
  OnyxScreenResourceApi get screenResource => const OnyxScreenResourceApi();
  OnyxReaderApi get reader => const OnyxReaderApi();
  OnyxEacApi get eac => const OnyxEacApi();

  /// WakeLock and Onyx screen-saver capabilities.
  OnyxPowerApi get power => const OnyxPowerApi();

  Future<String?> getPlatformVersion() {
    return OnyxDevicePluginPlatform.instance.getPlatformVersion();
  }
}
