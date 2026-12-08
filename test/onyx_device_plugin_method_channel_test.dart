import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onyx_device_plugin/onyx_device_plugin_method_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  MethodChannelOnyxDevicePlugin platform = MethodChannelOnyxDevicePlugin();
  const MethodChannel channel = MethodChannel('onyx_device_plugin');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          return '42';
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('getPlatformVersion', () async {
    expect(await platform.getPlatformVersion(), '42');
  });

  test('invokeMethod forwards arguments and parsed results', () async {
    MethodCall? received;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
          received = call;
          return 7;
        });
    expect(
      await platform.invokeMethod<int>('probe', <String, Object?>{'key': 'v'}),
      7,
    );
    expect(received!.method, 'probe');
    expect(received!.arguments, <String, Object?>{'key': 'v'});
  });

  test('invokeMethod propagates PlatformException', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
          throw PlatformException(code: 'onyx_sdk_error', message: 'boom');
        });
    await expectLater(
      platform.invokeMethod<void>('probe'),
      throwsA(
        isA<PlatformException>().having(
          (error) => error.code,
          'code',
          'onyx_sdk_error',
        ),
      ),
    );
  });
}
