import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'models.dart';

typedef OnyxPenViewCreatedCallback = void Function(
  OnyxPenController controller,
);
typedef OnyxPenStrokeCallback = void Function(OnyxPenStroke stroke);
typedef OnyxPenActiveCallback = void Function(OnyxPenPoint point);
typedef OnyxPenEventCallback = void Function(OnyxPenEvent event);

/// Stroke-down, moving and stroke-up phases, used for live stats and Flutter-side palm rejection.
enum OnyxPenEventType { started, progress, finished }

class OnyxPenEvent {
  const OnyxPenEvent(this.type, this.points);

  factory OnyxPenEvent.fromMap(Map<String, Object?> map) {
    return OnyxPenEvent(switch (map['type']) {
      'started' => OnyxPenEventType.started,
      'progress' => OnyxPenEventType.progress,
      _ => OnyxPenEventType.finished,
    }, (map['points'] as num?)?.toInt() ?? 0);
  }

  final OnyxPenEventType type;

  /// Point count so far during `progress`; 0 in other phases.
  final int points;
}

class OnyxPenController {
  OnyxPenController._(
    int viewId,
    this._onStroke,
    this._onPenActive,
    this._onEvent,
  ) : _channel = MethodChannel('onyx_device_plugin/pen_view_$viewId') {
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  /// Test-only controller factory for simulating native callbacks.
  @visibleForTesting
  static OnyxPenController createForTest(
    int viewId, {
    OnyxPenStrokeCallback? onStroke,
    OnyxPenActiveCallback? onPenActive,
    OnyxPenEventCallback? onEvent,
  }) => OnyxPenController._(viewId, onStroke, onPenActive, onEvent);

  /// Test-only entry point for simulating native-to-Dart calls.
  @visibleForTesting
  Future<void> handleCallForTest(MethodCall call) => _handleMethodCall(call);

  final MethodChannel _channel;
  OnyxPenStrokeCallback? _onStroke;
  OnyxPenActiveCallback? _onPenActive;
  OnyxPenEventCallback? _onEvent;

  Future<void> _handleMethodCall(MethodCall call) async {
    try {
      if (call.method == 'stroke') {
        final stroke = OnyxPenStroke.fromMap(onyxMap(call.arguments));
        debugPrint('[OnyxPenView] stroke: ${stroke.points.length} points');
        _onStroke?.call(stroke);
      } else if (call.method == 'penActive' && call.arguments != null) {
        _onPenActive?.call(OnyxPenPoint.fromMap(onyxMap(call.arguments)));
      } else if (call.method == 'penEvent') {
        final event = OnyxPenEvent.fromMap(onyxMap(call.arguments));
        debugPrint(
          '[OnyxPenView] penEvent: ${event.type.name} ${event.points}',
        );
        _onEvent?.call(event);
      }
    } catch (error, stackTrace) {
      // Rethrow so native receives an error reply; logcat records the failure.
      debugPrint('[OnyxPenView] ${call.method} failed: $error\n$stackTrace');
      rethrow;
    }
  }

  /// Start or pause receiving strokes.
  ///
  /// When paused, the stylus is still detected but no strokes are produced, for reading.
  Future<void> setInputEnabled(bool enabled) {
    return _channel.invokeMethod<void>('setInputEnabled', <String, Object?>{
      'enabled': enabled,
    });
  }

  /// Switch stroke rendering to the Onyx SDK app touch renderer.
  ///
  /// By default, `TouchHelper.create(view, callback)` uses
  /// `FEATURE_SF_TOUCH_RENDER` on stylus devices and reads only kernel Wacom events.
  /// Enabling this switches to `FEATURE_APP_TOUCH_RENDER`: the native SurfaceView
  /// forwards onTouch MotionEvents to the SDK, `EpdController` still draws natively
  /// with the current pen style, and [OnyxPenView.onStroke] reports the full points.
  /// Flutter is not involved in drawing.
  Future<void> setManualTouchCapture(bool enabled) {
    return _channel.invokeMethod<void>(
      'setManualTouchCapture',
      <String, Object?>{'enabled': enabled},
    );
  }

  /// Whether the SDK renders strokes directly to screen (lowest latency).
  ///
  /// When off, the SDK only sends points via [OnyxPenView.onStroke]; the host must
  /// draw them itself with Onyx SDK APIs if display is needed.
  Future<void> setRawRenderEnabled(bool enabled) {
    return _channel.invokeMethod<void>('setRawRenderEnabled', <String, Object?>{
      'enabled': enabled,
    });
  }

  /// Whether finger writing is allowed.
  Future<void> setFingerTouchEnabled(bool enabled) {
    return _channel.invokeMethod<void>(
      'setFingerTouchEnabled',
      <String, Object?>{'enabled': enabled},
    );
  }

  /// Set the screen stylus state; use together with finger-writing mode.
  Future<void> setFingerTouchState(OnyxPenFingerState state) {
    return _channel.invokeMethod<void>('setFingerTouchState', <String, Object?>{
      'state': state.nativeName,
    });
  }

  Future<void> setStyle(OnyxPenStyle style) {
    return _channel.invokeMethod<void>('setStyle', <String, Object?>{
      'style': style.nativeName,
    });
  }

  Future<void> setStrokeWidth(double width) {
    if (width <= 0) {
      throw ArgumentError.value(width, 'width', 'Must be greater than zero.');
    }
    return _channel.invokeMethod<void>('setStrokeWidth', <String, Object?>{
      'width': width,
    });
  }

  /// Set the stroke color. Use black on E-ink devices.
  Future<void> setColor(Color color) {
    return _channel.invokeMethod<void>('setColor', <String, Object?>{
      'color': color.toARGB32(),
    });
  }

  Future<void> setPenUpRefresh({required bool enabled, int timeMs = 400}) {
    if (timeMs < 0) {
      throw ArgumentError.value(timeMs, 'timeMs', 'Must not be negative.');
    }
    return _channel.invokeMethod<void>('setPenUpRefresh', <String, Object?>{
      'enabled': enabled,
      'timeMs': timeMs,
    });
  }

  /// Temporarily disable finger touch over the canvas while drawing to reject palm input.
  ///
  /// Off by default: it uses a system-wide CTP disabled area that can leave
  /// pages unclickable. The SDK already blocks finger writing; enable only when needed.
  Future<void> setDisableFingerTouchWhileWriting(bool enabled) {
    return _channel.invokeMethod<void>(
      'setDisableFingerTouchWhileWriting',
      <String, Object?>{'enabled': enabled},
    );
  }

  /// Lower the native Surface below Flutter while overlays are shown;
  /// `setZOrderOnTop` would otherwise cover overlays over the canvas.
  Future<void> setOverlayMode(bool enabled) {
    return _channel.invokeMethod<void>('setOverlayMode', <String, Object?>{
      'enabled': enabled,
    });
  }

  /// Reports whether a system-level CTP disable region is still active (device diagnostics).
  Future<bool> getCtpState() async =>
      await _channel.invokeMethod<bool>('getCtpState') ?? false;

  /// Auto-pause writing while system UI (e.g. notification shade) is shown. On by default.
  Future<void> setAutoPauseEnabled(bool enabled) {
    return _channel.invokeMethod<void>('setAutoPauseEnabled', <String, Object?>{
      'enabled': enabled,
    });
  }

  /// Switch between single-area and multi-area writing.
  Future<void> setRegionMode(OnyxPenRegionMode mode) {
    return _channel.invokeMethod<void>('setRegionMode', <String, Object?>{
      'mode': mode.nativeName,
    });
  }

  /// When enabled, hardware-eraser moving erase uses a plugin-managed offscreen bitmap.
  Future<void> setMoveEraserEnabled(bool enabled) {
    return _channel.invokeMethod<void>(
      'setMoveEraserEnabled',
      <String, Object?>{'enabled': enabled},
    );
  }

  /// Clear the canvas and accumulated strokes.
  Future<void> clear() => _channel.invokeMethod<void>('clear');

  /// Maximum touch pressure supported by the device.
  Future<double> getMaxTouchPressure() async {
    return await _channel.invokeMethod<double>('getMaxTouchPressure') ?? 0;
  }

  /// Smooth or thicken points by pen style and return drawable points.
  ///
  /// Pencil-like styles need no preprocessing and are returned unchanged.
  Future<List<OnyxPenPoint>> computeStrokePoints(
    OnyxPenStyle style,
    List<OnyxPenPoint> points,
    double width,
  ) async {
    if (points.isEmpty) return const <OnyxPenPoint>[];
    final result = await _channel.invokeMethod<List<Object?>>(
      'computeStrokePoints',
      <String, Object?>{
        'style': style.nativeName,
        'width': width,
        'points': points
            .map(
              (point) => <String, Object?>{
                'x': point.x,
                'y': point.y,
                'pressure': point.pressure,
                'size': point.size,
                'timestamp': point.timestamp,
              },
            )
            .toList(growable: false),
      },
    );
    return onyxList(result)
        .map((item) => OnyxPenPoint.fromMap(onyxMap(item)))
        .toList(growable: false);
  }

  /// Query native TouchHelper creation, input and rendering state.
  Future<OnyxPenState> getPenState() async {
    final result = await _channel.invokeMethod<Object?>('getPenState');
    return OnyxPenState.fromMap(onyxMap(result));
  }

  /// Set multiple optional TouchHelper switches at once; unspecified ones are unchanged.
  Future<void> configurePen(OnyxPenOptions options) {
    return _channel.invokeMethod<void>('configurePen', <String, Object?>{
      'options': options.toMap(),
    });
  }

  /// Set a writing exclusion area (SDK `setExcludeRect`).
  Future<void> setExcludeRects(List<OnyxRect> rects) {
    return _channel.invokeMethod<void>('setExcludeRects', <String, Object?>{
      'rects': rects.map((rect) => rect.toMap()).toList(growable: false),
    });
  }

  Future<void> restartPenDrawing() =>
      _channel.invokeMethod<void>('restartPenDrawing');

  Future<void> resetPenDefaults() =>
      _channel.invokeMethod<void>('resetPenDefaults');

  /// Force raw input on or off, bypassing the state machine.
  Future<void> forceSetPenEnabled(bool enabled) {
    return _channel.invokeMethod<void>('forceSetPenEnabled', <String, Object?>{
      'enabled': enabled,
    });
  }

  /// Map `[x1, y1, x2, y2, ...]` between View / EPD / raw touch coordinate spaces.
  Future<List<double>> mapPoints(
    List<double> points, {
    OnyxPointMapping mapping = OnyxPointMapping.toView,
  }) async {
    final result = await _channel.invokeMethod<Object?>(
      'mapPoints',
      <String, Object?>{'points': points, 'mapping': mapping.nativeName},
    );
    return onyxList(onyxMap(result)['points'])
        .map((item) => (item as num?)?.toDouble() ?? 0)
        .toList(growable: false);
  }

  /// Use 1.5.9 `TouchPointProcessor` for RDP simplification or uniform downsampling.
  ///
  /// [tolerance] is the algorithm threshold; omitted means the SDK default.
  /// [OnyxStrokeFilterResult] reports point counts before and after filtering.
  Future<OnyxStrokeFilterResult> filterStrokePoints(
    List<OnyxPenPoint> points, {
    OnyxStrokeFilterAlgorithm algorithm = OnyxStrokeFilterAlgorithm.rdp,
    double? tolerance,
  }) async {
    final result = await _channel.invokeMethod<Object?>(
      'filterStrokePoints',
      <String, Object?>{
        'points': points.map((point) => point.toMap()).toList(growable: false),
        'algorithm': algorithm.nativeName,
        'tolerance': ?tolerance,
      },
    );
    return OnyxStrokeFilterResult.fromMap(onyxMap(result));
  }

  /// Resets SDK stroke-filter counters (logcat diagnostics only).
  Future<void> resetStrokeFilterStats() =>
      _channel.invokeMethod<void>('resetStrokeFilterStats');

  /// Dumps SDK stroke-filter counters to logcat.
  Future<void> dumpStrokeFilterStats() =>
      _channel.invokeMethod<void>('dumpStrokeFilterStats');

  /// Configure per-segment pen styles for screen writing areas (1.3.7 `StrokeConfig`).
  Future<void> setStrokeRegionConfig(
    OnyxRect rect,
    List<OnyxStrokeRegionConfig> configs,
  ) {
    return _channel.invokeMethod<void>(
      'setStrokeRegionConfig',
      <String, Object?>{
        'rect': rect.toMap(),
        'configs': configs
            .map((config) => config.toMap())
            .toList(growable: false),
      },
    );
  }

  Future<void> clearStrokeRegionConfig() =>
      _channel.invokeMethod<void>('clearStrokeRegionConfig');

  /// Set multiple writing/exclusion areas with 1.5.9 `PenRect`.
  ///
  /// [matrix] holds 9 values of a 3x3 transform; empty areas fall back to the full view.
  Future<void> setWritingRegions({
    List<OnyxRect> limitRects = const <OnyxRect>[],
    List<OnyxRect> excludeRects = const <OnyxRect>[],
    List<double>? matrix,
  }) {
    return _channel.invokeMethod<void>('setWritingRegions', <String, Object?>{
      'limitRects': limitRects
          .map((rect) => rect.toMap())
          .toList(growable: false),
      'excludeRects': excludeRects
          .map((rect) => rect.toMap())
          .toList(growable: false),
      'matrix': ?matrix,
    });
  }

  /// Draw a PNG/JPEG bitmap directly to the screen writing layer (1.3.7).
  Future<bool> drawStrokeBitmap(
    Uint8List bitmap, {
    int x = 0,
    int y = 0,
  }) async {
    return await _channel.invokeMethod<bool>(
          'drawStrokeBitmap',
          <String, Object?>{'bitmap': bitmap, 'x': x, 'y': y},
        ) ??
        false;
  }

  /// Start the 1.5.9 `EpdPenManager` instance pipeline.
  ///
  /// It is mutually exclusive with TouchHelper raw drawing; call [setInputEnabled]
  /// to disable raw input first. [updateMode] uses the SDK `UpdateMode` name.
  Future<void> startManagedPenDrawing({
    OnyxPenStyle? style,
    String? updateMode,
  }) {
    return _channel.invokeMethod<void>(
      'startManagedPenDrawing',
      <String, Object?>{
        if (style != null) 'style': style.nativeName,
        'updateMode': ?updateMode,
      },
    );
  }

  Future<void> feedManagedPenPoint(
    double x,
    double y, {
    required OnyxManagedPenPhase phase,
  }) {
    return _channel.invokeMethod<void>('feedManagedPenPoint', <String, Object?>{
      'x': x,
      'y': y,
      'phase': phase.nativeName,
    });
  }

  Future<void> stopManagedPenDrawing() =>
      _channel.invokeMethod<void>('stopManagedPenDrawing');

  /// Pause or resume `EpdPenManager` managed drawing without clearing strokes.
  Future<void> pauseManagedPenDrawing() =>
      _channel.invokeMethod<void>('pauseManagedPenDrawing');

  Future<void> resumeManagedPenDrawing() =>
      _channel.invokeMethod<void>('resumeManagedPenDrawing');

  /// Append a quadratic Bezier segment (managed drawing only).
  Future<void> appendManagedCurvePoint(
    double x,
    double y, {
    required OnyxUpdateMode mode,
  }) {
    return _channel.invokeMethod<void>(
      'appendManagedCurvePoint',
      <String, Object?>{'x': x, 'y': y, 'mode': mode.nativeName},
    );
  }

  /// Start a manual stroke, bypassing TouchHelper and supplying coordinates.
  Future<void> beginManualStroke({OnyxPenStyle? style, double? width}) {
    final arguments = <String, Object?>{};
    if (style != null) arguments['style'] = style.nativeName;
    if (width != null) arguments['width'] = width;
    return _channel.invokeMethod<void>('beginManualStroke', arguments);
  }

  /// Append a manual stroke point in logical pixels relative to [OnyxPenView] top-left.
  Future<void> feedManualPoint(
    double x,
    double y, {
    double pressure = 0,
    double size = 0,
    int? timestamp,
  }) {
    return _channel.invokeMethod<void>('feedManualPoint', <String, Object?>{
      'point': <String, Object?>{
        'x': x,
        'y': y,
        'pressure': pressure,
        'size': size,
        'timestamp': timestamp ?? DateTime.now().millisecondsSinceEpoch,
      },
    });
  }

  /// Append manual points in a batch to avoid one channel call per point.
  ///
  /// Coordinates follow [feedManualPoint]; an empty [points] makes no call.
  Future<void> feedManualPoints(List<OnyxPenPoint> points) {
    if (points.isEmpty) return Future<void>.value();
    return _channel.invokeMethod<void>('feedManualPoints', <String, Object?>{
      'points': points.map((point) => point.toMap()).toList(growable: false),
    });
  }

  /// End a manual stroke.
  Future<void> finishManualStroke(
    double x,
    double y, {
    double pressure = 0,
    double size = 0,
    int? timestamp,
  }) {
    return _channel.invokeMethod<void>('finishManualStroke', <String, Object?>{
      'point': <String, Object?>{
        'x': x,
        'y': y,
        'pressure': pressure,
        'size': size,
        'timestamp': timestamp ?? DateTime.now().millisecondsSinceEpoch,
      },
    });
  }

  void _updateCallback(
    OnyxPenStrokeCallback? callback,
    OnyxPenActiveCallback? penActiveCallback,
    OnyxPenEventCallback? eventCallback,
  ) {
    _onStroke = callback;
    _onPenActive = penActiveCallback;
    _onEvent = eventCallback;
  }

  void _dispose() {
    _channel.setMethodCallHandler(null);
  }
}

class OnyxPenView extends StatefulWidget {
  const OnyxPenView({
    super.key,
    this.onViewCreated,
    this.onStroke,
    this.onPenActive,
    this.onPenEvent,
    this.initialStyle = OnyxPenStyle.pencil,
    this.initialStrokeWidth = 3,
    this.initialColor = const Color(0xFF000000),
    this.rawRenderEnabled = true,
    this.inputEnabled = true,
    this.fingerTouchEnabled = false,
    this.penUpRefreshEnabled = false,
    this.penUpRefreshTimeMs = 400,
    this.disableFingerTouchWhileWriting = false,
    this.autoPauseEnabled = true,
    this.regionMode = OnyxPenRegionMode.single,
    this.moveEraserEnabled = false,
  });

  final OnyxPenViewCreatedCallback? onViewCreated;
  final OnyxPenStrokeCallback? onStroke;

  /// Fires when the stylus enters sensing range; coordinates are logical view pixels.
  final OnyxPenActiveCallback? onPenActive;

  /// Stroke-down/move/up events for live stats and Flutter-side palm rejection.
  final OnyxPenEventCallback? onPenEvent;

  final OnyxPenStyle initialStyle;
  final double initialStrokeWidth;

  /// Use black on E-ink devices.
  final Color initialColor;
  final bool rawRenderEnabled;
  final bool inputEnabled;
  final bool fingerTouchEnabled;
  final bool penUpRefreshEnabled;
  final int penUpRefreshTimeMs;
  final bool disableFingerTouchWhileWriting;
  final bool autoPauseEnabled;
  final OnyxPenRegionMode regionMode;
  final bool moveEraserEnabled;

  /// Test-only view of the PlatformView creation parameters.
  @visibleForTesting
  Map<String, Object?> creationParamsForTest() => <String, Object?>{
    'style': initialStyle.nativeName,
    'strokeWidth': initialStrokeWidth,
    'strokeColor': initialColor.toARGB32(),
    'rawRenderEnabled': rawRenderEnabled,
    'inputEnabled': inputEnabled,
    'fingerTouchEnabled': fingerTouchEnabled,
    'penUpRefreshEnabled': penUpRefreshEnabled,
    'penUpRefreshTimeMs': penUpRefreshTimeMs,
    'disableFingerTouchWhileWriting': disableFingerTouchWhileWriting,
    'autoPauseEnabled': autoPauseEnabled,
    'regionMode': regionMode.nativeName,
    'moveEraserEnabled': moveEraserEnabled,
  };

  @override
  State<OnyxPenView> createState() => _OnyxPenViewState();
}

class _OnyxPenViewState extends State<OnyxPenView> {
  OnyxPenController? _controller;

  @override
  void didUpdateWidget(OnyxPenView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller?._updateCallback(
      widget.onStroke,
      widget.onPenActive,
      widget.onPenEvent,
    );
  }

  @override
  void dispose() {
    _controller?._dispose();
    super.dispose();
  }

  void _onPlatformViewCreated(int viewId) {
    final controller = OnyxPenController._(
      viewId,
      widget.onStroke,
      widget.onPenActive,
      widget.onPenEvent,
    );
    _controller = controller;
    widget.onViewCreated?.call(controller);
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const Center(child: Text('OnyxPenView 仅支持 Android。'));
    }
    final creationParams = widget.creationParamsForTest();
    // Hybrid Composition is required: Virtual Display/texture mode renders the native
    // view to a texture, so the Onyx EPD writing layer cannot bind a real window and
    // strokes never appear. `initSurfaceAndroidView` still defaults to texture
    // (hybrid: false); only `initExpensiveAndroidView` creates a hybrid controller and
    // inserts the SurfaceView into the FlutterView tree.
    return PlatformViewLink(
      viewType: 'onyx_device_plugin/pen_view',
      surfaceFactory: (context, controller) => AndroidViewSurface(
        controller: controller as AndroidViewController,
        gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
        hitTestBehavior: PlatformViewHitTestBehavior.opaque,
      ),
      onCreatePlatformView: (params) {
        return PlatformViewsService.initExpensiveAndroidView(
            id: params.id,
            viewType: 'onyx_device_plugin/pen_view',
            layoutDirection:
                Directionality.maybeOf(context) ?? TextDirection.ltr,
            creationParams: creationParams,
            creationParamsCodec: const StandardMessageCodec(),
            onFocus: () => params.onFocusChanged(true),
          )
          ..addOnPlatformViewCreatedListener(params.onPlatformViewCreated)
          ..addOnPlatformViewCreatedListener(_onPlatformViewCreated)
          ..create();
      },
    );
  }
}
