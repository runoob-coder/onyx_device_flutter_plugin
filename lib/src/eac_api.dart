import 'api_base.dart';
import 'models.dart';

final class OnyxEacApi extends OnyxApiBase {
  const OnyxEacApi();

  Future<OnyxEacStatus> getStatus() async {
    final result = await invoke<Object?>('eac.getStatus');
    return OnyxEacStatus.fromMap(onyxMap(result));
  }

  Future<void> setSupported(bool enabled) {
    return invoke<void>('eac.setSupported', <String, Object?>{
      'enabled': enabled,
    });
  }

  Future<void> setEnabled(bool enabled) {
    return invoke<void>('eac.setEnabled', <String, Object?>{
      'enabled': enabled,
    });
  }

  Future<void> setRefreshConfigEnabled(bool enabled) {
    return invoke<void>('eac.setRefreshConfigEnabled', <String, Object?>{
      'enabled': enabled,
    });
  }

  Future<void> setFollowSystemRotation(bool enabled) {
    return invoke<void>('eac.setFollowSystemRotation', <String, Object?>{
      'enabled': enabled,
    });
  }
}
