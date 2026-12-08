import 'api_base.dart';
import 'models.dart';

final class OnyxDictionaryApi extends OnyxApiBase {
  const OnyxDictionaryApi();

  Future<OnyxDictionaryResult> query(String keyword) async {
    final trimmed = keyword.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(keyword, 'keyword', 'Must not be empty.');
    }
    final result = await invoke<Object?>('dictionary.query', <String, Object?>{
      'keyword': trimmed,
    });
    return OnyxDictionaryResult.fromMap(onyxMap(result));
  }
}

final class OnyxScreenResourceApi extends OnyxApiBase {
  const OnyxScreenResourceApi();

  Future<bool> setImage(OnyxScreenResource resource, String filePath) async {
    if (filePath.trim().isEmpty) {
      throw ArgumentError.value(filePath, 'filePath', 'Must not be empty.');
    }
    return await invoke<bool>('screenResource.setImage', <String, Object?>{
          'resource': resource.nativeName,
          'filePath': filePath,
        }) ??
        false;
  }

  /// Pre-check an image with the SDK before setting it as screen saver, shutdown image or wallpaper.
  Future<bool> checkImageFile(String filePath) async {
    return await invoke<bool>(
          'screenResource.checkFileValid',
          <String, Object?>{'filePath': filePath},
        ) ??
        false;
  }

  /// Read the current screen-saver configuration from `ScreenSaverManager`.
  Future<OnyxScreenSaverConfig> getScreenSaverConfig() async {
    final result = await invoke<Object?>('screenResource.getScreenSaverConfig');
    return OnyxScreenSaverConfig.fromMap(onyxMap(result));
  }

  /// Set all screen-saver parameters at once. Use directories and formats recognized by the SDK.
  Future<void> setAllScreenSaver({
    required String name,
    required String targetFormat,
    required String targetDir,
    required int initialNumber,
    required int picRotateDegrees,
  }) {
    if (name.trim().isEmpty ||
        targetFormat.trim().isEmpty ||
        targetDir.trim().isEmpty) {
      throw ArgumentError.value(
        name,
        'name',
        'name/targetFormat/targetDir must not be empty.',
      );
    }
    return invoke<void>('screenResource.setAllScreenSaver', <String, Object?>{
      'name': name,
      'targetFormat': targetFormat,
      'targetDir': targetDir,
      'initialNumber': initialNumber,
      'picRotateDegrees': picRotateDegrees,
    });
  }
}

final class OnyxReaderApi extends OnyxApiBase {
  const OnyxReaderApi();

  Future<void> openBook(String filePath) {
    if (filePath.trim().isEmpty) {
      throw ArgumentError.value(filePath, 'filePath', 'Must not be empty.');
    }
    return invoke<void>('reader.openBook', <String, Object?>{
      'filePath': filePath,
    });
  }

  Future<String> queryProgress(String filePath) async {
    if (filePath.trim().isEmpty) {
      throw ArgumentError.value(filePath, 'filePath', 'Must not be empty.');
    }
    return await invoke<String>('reader.queryProgress', <String, Object?>{
          'filePath': filePath,
        }) ??
        '';
  }

  Future<void> restartReaderProcess() {
    return invoke<void>('reader.restartProcess');
  }
}
