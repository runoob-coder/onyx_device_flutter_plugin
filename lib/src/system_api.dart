import 'api_base.dart';
import 'models.dart';

final class OnyxSystemApi extends OnyxApiBase {
  const OnyxSystemApi();

  Future<bool> isFullScreen() async {
    return await invoke<bool>('system.isFullScreen') ?? false;
  }

  Future<void> setFullScreen(bool enabled) {
    return invoke<void>('system.setFullScreen', <String, Object?>{
      'enabled': enabled,
    });
  }

  Future<void> openSetting(OnyxSettingPage page) {
    return invoke<void>('system.openSetting', <String, Object?>{
      'page': page.nativeName,
    });
  }

  Future<void> openModule(
    OnyxSystemModule module, {
    String? path,
    OnyxNoteRoute? noteRoute,
  }) {
    return invoke<void>('system.openModule', <String, Object?>{
      'module': module.nativeName,
      if (path != null && path.isNotEmpty) 'path': path,
      if (noteRoute != null) 'noteRoute': noteRoute.nativeName,
    });
  }

  Future<int> getRotation() async {
    return await invoke<int>('system.getRotation') ?? 0;
  }

  Future<void> setRotation(int degrees, {bool affectSystem = false}) {
    if (!const <int>{0, 90, 180, 270}.contains(degrees)) {
      throw ArgumentError.value(
        degrees,
        'degrees',
        'Only 0, 90, 180 and 270 are supported.',
      );
    }
    return invoke<void>('system.setRotation', <String, Object?>{
      'degrees': degrees,
      'affectSystem': affectSystem,
    });
  }

  /// Send the private app-optimization broadcast that controls full-screen optimization for an app.
  ///
  /// Onyx-private protocol; effective only on the Onyx system launcher.
  Future<void> setAppOptimize({
    required String packageName,
    required bool fullScreen,
  }) {
    if (packageName.trim().isEmpty) {
      throw ArgumentError.value(
        packageName,
        'packageName',
        'Must not be empty.',
      );
    }
    return invoke<void>('system.setAppOptimize', <String, Object?>{
      'packageName': packageName,
      'fullScreen': fullScreen,
    });
  }

  /// Toggle the system three-finger gesture (broadcast added in 1.5.9).
  Future<void> setThreePointGestureEnabled(bool enabled) {
    return invoke<void>('system.setThreePointGestureEnabled', <String, Object?>{
      'enabled': enabled,
    });
  }

  /// Notify the system of Notes split-screen state (broadcast added in 1.5.9).
  Future<void> sendNoteSplitScreenState(bool enabled) {
    return invoke<void>('system.sendNoteSplitScreenState', <String, Object?>{
      'enabled': enabled,
    });
  }

  /// Request a library refresh; a null [path] refreshes the whole library.
  Future<void> sendRefreshLibraryBroadcast({bool force = false, String? path}) {
    return invoke<void>('system.sendRefreshLibraryBroadcast', <String, Object?>{
      'force': force,
      'path': ?path,
    });
  }

  /// Request KCB data from Notes (broadcast added in 1.5.9).
  Future<void> requestNoteKcbData() =>
      invoke<void>('system.requestNoteKcbData');

  /// System display rotation (Surface.ROTATION_*, 0/1/2/3).
  Future<int> getDisplayRotation() async {
    return await invoke<int>('system.getDisplayRotation') ?? 0;
  }

  Future<void> setStatusBarEnabled(bool enabled) {
    return invoke<void>('system.setStatusBarEnabled', <String, Object?>{
      'enabled': enabled,
    });
  }

  /// Open the system volume panel.
  Future<void> showVolumePanel() => invoke<void>('system.showVolumePanel');

  /// Let the current app follow system rotation.
  Future<void> followSystemRotation(int degrees) {
    return invoke<void>('system.followSystemRotation', <String, Object?>{
      'degrees': degrees,
    });
  }

  /// System-wide color inversion (global dark mode) state.
  Future<bool> getInversion() async {
    return await invoke<bool>('system.getInversion') ?? false;
  }

  Future<void> setInversion(bool enabled) {
    return invoke<void>('system.setInversion', <String, Object?>{
      'enabled': enabled,
    });
  }
}
