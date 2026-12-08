import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'models.dart';

typedef OnyxWebViewCreatedCallback = void Function(
  OnyxWebViewController controller,
);
typedef OnyxWebStrokeCallback = void Function(OnyxPenStroke stroke);

class OnyxWebViewController {
  OnyxWebViewController._(int viewId, this._onStroke)
    : _channel = MethodChannel('onyx_device_plugin/web_view_$viewId') {
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  /// Test-only controller factory for simulating native callbacks.
  @visibleForTesting
  static OnyxWebViewController createForTest(
    int viewId, {
    OnyxWebStrokeCallback? onStroke,
  }) => OnyxWebViewController._(viewId, onStroke);

  /// Test-only entry point for simulating native-to-Dart calls.
  @visibleForTesting
  Future<void> handleCallForTest(MethodCall call) => _handleMethodCall(call);

  final MethodChannel _channel;
  OnyxWebStrokeCallback? _onStroke;

  Future<void> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'stroke':
        _onStroke?.call(OnyxPenStroke.fromMap(onyxMap(call.arguments)));
      case 'penExitRequested':
        _onPenExitRequested?.call();
    }
  }

  VoidCallback? _onPenExitRequested;

  Future<void> loadUrl(String url) {
    return _channel.invokeMethod<void>('loadUrl', <String, Object?>{
      'url': url,
    });
  }

  Future<void> reload() => _channel.invokeMethod<void>('reload');

  Future<bool> canGoBack() async {
    return await _channel.invokeMethod<bool>('canGoBack') ?? false;
  }

  Future<void> goBack() => _channel.invokeMethod<void>('goBack');

  /// Toggle Onyx WebView E-ink contrast optimization.
  ///
  /// Automatically disabled while writing to avoid interfering with raw input rendering.
  Future<void> setContrastOptimize(bool enabled) {
    return _channel.invokeMethod<void>('setContrastOptimize', <String, Object?>{
      'enabled': enabled,
    });
  }

  /// Enable or disable low-latency writing on this WebView.
  Future<void> setPenEnabled(bool enabled) {
    return _channel.invokeMethod<void>('setPenEnabled', <String, Object?>{
      'enabled': enabled,
    });
  }

  Future<void> setPenStyle(OnyxPenStyle style) {
    return _channel.invokeMethod<void>('setPenStyle', <String, Object?>{
      'style': style.nativeName,
    });
  }

  Future<void> setPenWidth(double width) {
    if (width <= 0) {
      throw ArgumentError.value(width, 'width', 'Must be greater than zero.');
    }
    return _channel.invokeMethod<void>('setPenWidth', <String, Object?>{
      'width': width,
    });
  }

  /// Clear strokes on the page by reloading it.
  Future<void> clearPen() => _channel.invokeMethod<void>('clearPen');

  /// Fires when page JavaScript calls `android.exitPenMode()`.
  set onPenExitRequested(VoidCallback? callback) {
    _onPenExitRequested = callback;
  }

  void _updateStrokeCallback(OnyxWebStrokeCallback? callback) {
    _onStroke = callback;
  }

  void _dispose() {
    _channel.setMethodCallHandler(null);
  }
}

class OnyxWebView extends StatefulWidget {
  const OnyxWebView({
    super.key,
    required this.initialUrl,
    this.contrastOptimize = false,
    this.javaScriptEnabled = false,
    this.penEnabled = false,
    this.initialPenStyle = OnyxPenStyle.pencil,
    this.initialPenWidth = 3,
    this.onViewCreated,
    this.onStroke,
    this.onPenExitRequested,
  });

  final String initialUrl;
  final bool contrastOptimize;
  final bool javaScriptEnabled;

  /// Whether writing directly on the page is enabled.
  final bool penEnabled;

  /// Initial pen style and width are passed at creation; later changes use
  /// [OnyxWebViewController.setPenStyle] / [OnyxWebViewController.setPenWidth].
  final OnyxPenStyle initialPenStyle;
  final double initialPenWidth;
  final OnyxWebViewCreatedCallback? onViewCreated;
  final OnyxWebStrokeCallback? onStroke;
  final VoidCallback? onPenExitRequested;

  @override
  State<OnyxWebView> createState() => _OnyxWebViewState();
}

class _OnyxWebViewState extends State<OnyxWebView> {
  OnyxWebViewController? _controller;

  @override
  void didUpdateWidget(OnyxWebView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controller = _controller;
    if (controller == null) return;
    controller._updateStrokeCallback(widget.onStroke);
    controller.onPenExitRequested = widget.onPenExitRequested;
  }

  @override
  void dispose() {
    _controller?._dispose();
    super.dispose();
  }

  void _onPlatformViewCreated(int viewId) {
    final controller = OnyxWebViewController._(viewId, widget.onStroke);
    controller.onPenExitRequested = widget.onPenExitRequested;
    _controller = controller;
    widget.onViewCreated?.call(controller);
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const Center(child: Text('OnyxWebView 仅支持 Android。'));
    }
    return AndroidView(
      viewType: 'onyx_device_plugin/web_view',
      onPlatformViewCreated: _onPlatformViewCreated,
      creationParams: <String, Object?>{
        'url': widget.initialUrl,
        'contrastOptimize': widget.contrastOptimize,
        'javaScriptEnabled': widget.javaScriptEnabled,
        'penEnabled': widget.penEnabled,
        'style': widget.initialPenStyle.nativeName,
        'width': widget.initialPenWidth,
      },
      creationParamsCodec: const StandardMessageCodec(),
      hitTestBehavior: PlatformViewHitTestBehavior.opaque,
    );
  }
}
