import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

import 'package:onyx_device_plugin/onyx_device_plugin.dart';

import '../eink_theme.dart';
import '../widgets/common.dart';

const _plugin = OnyxDevicePlugin();

// E-ink writing uses black only, so no color picker is offered.
class PenPage extends StatefulWidget {
  const PenPage({super.key, this.onViewCreated});

  /// Exposes the PlatformView controller to device integration tests; the app does not use it.
  final OnyxPenViewCreatedCallback? onViewCreated;

  @override
  State<PenPage> createState() => _PenPageState();
}

/// High-frequency stroke stats live in one notifier: callbacks rebuild only its listeners,
/// not the Scaffold / AndroidView / toolbar, avoiding needless E-ink repaints.
class _PenStats {
  const _PenStats({
    this.strokeCount = 0,
    this.pointCount = 0,
    this.penActiveCount = 0,
    this.livePoints = 0,
    this.lastStroke,
  });

  static const empty = _PenStats();

  final int strokeCount;
  final int pointCount;
  final int penActiveCount;

  /// Points received in the current stroke; updates before stroke-up for device observation.
  final int livePoints;
  final OnyxPenStroke? lastStroke;

  _PenStats onStroke(OnyxPenStroke stroke) => _PenStats(
    strokeCount: strokeCount + 1,
    pointCount: pointCount + stroke.points.length,
    penActiveCount: penActiveCount,
    livePoints: 0,
    lastStroke: stroke,
  );

  _PenStats onPenActive() => _PenStats(
    strokeCount: strokeCount,
    pointCount: pointCount,
    penActiveCount: penActiveCount + 1,
    livePoints: livePoints,
    lastStroke: lastStroke,
  );

  _PenStats onProgress(int points) => _PenStats(
    strokeCount: strokeCount,
    pointCount: pointCount,
    penActiveCount: penActiveCount,
    livePoints: points,
    lastStroke: lastStroke,
  );
}

/// Snapshot of writing settings. The dialog keeps local state; edits do not rebuild the canvas page.
class _PenSettings {
  const _PenSettings({
    this.rawRenderEnabled = true,
    this.fingerTouchEnabled = false,
    this.penUpRefreshEnabled = false,
    this.penUpRefreshTimeMs = 400,
    this.disableFingerTouchWhileWriting = false,
    this.autoPauseEnabled = true,
    this.regionMode = OnyxPenRegionMode.single,
    this.moveEraserEnabled = false,
  });

  final bool rawRenderEnabled;
  final bool fingerTouchEnabled;
  final bool penUpRefreshEnabled;
  final int penUpRefreshTimeMs;
  final bool disableFingerTouchWhileWriting;
  final bool autoPauseEnabled;
  final OnyxPenRegionMode regionMode;
  final bool moveEraserEnabled;

  _PenSettings copyWith({
    bool? rawRenderEnabled,
    bool? fingerTouchEnabled,
    bool? penUpRefreshEnabled,
    int? penUpRefreshTimeMs,
    bool? disableFingerTouchWhileWriting,
    bool? autoPauseEnabled,
    OnyxPenRegionMode? regionMode,
    bool? moveEraserEnabled,
  }) => _PenSettings(
    rawRenderEnabled: rawRenderEnabled ?? this.rawRenderEnabled,
    fingerTouchEnabled: fingerTouchEnabled ?? this.fingerTouchEnabled,
    penUpRefreshEnabled: penUpRefreshEnabled ?? this.penUpRefreshEnabled,
    penUpRefreshTimeMs: penUpRefreshTimeMs ?? this.penUpRefreshTimeMs,
    disableFingerTouchWhileWriting:
        disableFingerTouchWhileWriting ?? this.disableFingerTouchWhileWriting,
    autoPauseEnabled: autoPauseEnabled ?? this.autoPauseEnabled,
    regionMode: regionMode ?? this.regionMode,
    moveEraserEnabled: moveEraserEnabled ?? this.moveEraserEnabled,
  );
}

class _PenPageState extends State<PenPage> {
  OnyxPenController? _controller;

  final ValueNotifier<_PenStats> _stats = ValueNotifier<_PenStats>(
    _PenStats.empty,
  );
  final ValueNotifier<OnyxPenState?> _penState = ValueNotifier<OnyxPenState?>(
    null,
  );
  final ValueNotifier<double> _maxPressure = ValueNotifier<double>(0);
  final ValueNotifier<double> _width = ValueNotifier<double>(3);
  final ValueNotifier<OnyxPenStyle> _style = ValueNotifier<OnyxPenStyle>(
    OnyxPenStyle.pencil,
  );
  final ValueNotifier<bool> _inputEnabled = ValueNotifier<bool>(true);
  final ValueNotifier<bool> _toolbarCollapsed = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _manualPipeline = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _regionsEnabled = ValueNotifier<bool>(false);

  /// Whether a stroke is active. Palm rejection only wraps an AbsorbPointer; system CTP stays untouched.
  final ValueNotifier<bool> _writing = ValueNotifier<bool>(false);
  final ValueNotifier<OnyxPenFingerState> _fingerState =
      ValueNotifier<OnyxPenFingerState>(OnyxPenFingerState.drawing);
  final ValueNotifier<_PenSettings> _settings = ValueNotifier<_PenSettings>(
    const _PenSettings(),
  );

  /// PlatformView creationParams apply only at creation; cache the widget so parameter
  /// changes do not rebuild AndroidView. Later changes go through controller commands.
  late final OnyxPenView _penView = OnyxPenView(
    onViewCreated: _onViewCreated,
    onStroke: _onStroke,
    onPenActive: _onPenActive,
    onPenEvent: _onPenEvent,
    initialStyle: _style.value,
    initialStrokeWidth: _width.value,
    rawRenderEnabled: _settings.value.rawRenderEnabled,
    inputEnabled: _inputEnabled.value,
    fingerTouchEnabled: _settings.value.fingerTouchEnabled,
    penUpRefreshEnabled: _settings.value.penUpRefreshEnabled,
    penUpRefreshTimeMs: _settings.value.penUpRefreshTimeMs,
    disableFingerTouchWhileWriting:
        _settings.value.disableFingerTouchWhileWriting,
    autoPauseEnabled: _settings.value.autoPauseEnabled,
    regionMode: _settings.value.regionMode,
    moveEraserEnabled: _settings.value.moveEraserEnabled,
  );

  @override
  void dispose() {
    _controller = null;
    _stats.dispose();
    _penState.dispose();
    _maxPressure.dispose();
    _width.dispose();
    _style.dispose();
    _inputEnabled.dispose();
    _toolbarCollapsed.dispose();
    _manualPipeline.dispose();
    _regionsEnabled.dispose();
    _writing.dispose();
    _fingerState.dispose();
    _settings.dispose();
    super.dispose();
  }

  void _onViewCreated(OnyxPenController controller) {
    _controller = controller;
    widget.onViewCreated?.call(controller);
    _loadMaxPressure();
  }

  void _onStroke(OnyxPenStroke stroke) {
    // Strokes are drawn by the native SDK; Dart only collects stats and point diagnostics.
    if (mounted) _stats.value = _stats.value.onStroke(stroke);
  }

  void _onPenActive(OnyxPenPoint _) {
    if (mounted) _stats.value = _stats.value.onPenActive();
  }

  void _onPenEvent(OnyxPenEvent event) {
    if (!mounted) return;
    _writing.value = event.type != OnyxPenEventType.finished;
    if (event.type == OnyxPenEventType.progress) {
      _stats.value = _stats.value.onProgress(event.points);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    DemoResultScope.report(context, message, isError: isError);
  }

  /// All controller calls go here: unready view or native PlatformException is reported
  /// in the persistent result bar instead of failing silently or throwing.
  Future<void> _call(
    String label,
    Future<void> Function(OnyxPenController controller) action, {
    String? success,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = _controller;
    if (controller == null) {
      _showMessage(l10n.penActionFailedNotReady(label), isError: true);
      return;
    }
    try {
      await action(controller);
      if (success != null) _showMessage(success);
    } catch (error) {
      _showMessage(l10n.penActionFailed(label, error), isError: true);
    }
  }

  Future<void> _loadMaxPressure() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = _controller;
    if (controller == null) return;
    try {
      final pressure = await controller.getMaxTouchPressure();
      if (mounted) _maxPressure.value = pressure;
    } catch (error) {
      _showMessage(l10n.readMaxPressureFailed(error), isError: true);
    }
  }

  Future<void> _computeStrokePoints() async {
    final l10n = AppLocalizations.of(context)!;
    final stroke = _stats.value.lastStroke;
    if (stroke == null) {
      _showMessage(l10n.writeStrokeFirst);
      return;
    }
    await _call(l10n.computePoints, (controller) async {
      final computed = await controller.computeStrokePoints(
        _style.value,
        stroke.points,
        _width.value,
      );
      _showMessage(
        l10n.computedPoints(
          _style.value.name,
          stroke.points.length,
          computed.length,
        ),
      );
    });
  }

  Future<void> _filterStrokePoints() async {
    final l10n = AppLocalizations.of(context)!;
    final stroke = _stats.value.lastStroke;
    if (stroke == null) {
      _showMessage(l10n.writeStrokeFirst);
      return;
    }
    await _call(l10n.rdpFilter, (controller) async {
      final result = await controller.filterStrokePoints(stroke.points);
      _showMessage(l10n.rdpResult(result.originalCount, result.filteredCount));
    });
  }

  Future<void> _showPenState() async {
    final l10n = AppLocalizations.of(context)!;
    await _call(l10n.touchHelperQuery, (controller) async {
      final state = await controller.getPenState();
      if (mounted) _penState.value = state;
      await controller.configurePen(
        const OnyxPenOptions(sideBtnErase: true, filterRepeatMovePoint: true),
      );
      _showMessage(
        l10n.penState(state.created, state.inputEnabled, state.renderEnabled),
      );
    });
  }

  Future<void> _toggleWritingRegions() async {
    final l10n = AppLocalizations.of(context)!;
    final enabled = !_regionsEnabled.value;
    _regionsEnabled.value = enabled;
    await _call(enabled ? l10n.enableMultiRegion : l10n.restoreFullRegion, (
      controller,
    ) async {
      if (enabled) {
        await controller.setWritingRegions(
          limitRects: const [
            OnyxRect(0, 0, 300, 900),
            OnyxRect(300, 0, 600, 900),
          ],
          excludeRects: const [OnyxRect(280, 420, 320, 480)],
        );
      } else {
        await controller.setWritingRegions();
      }
    }, success: enabled ? l10n.multiRegionEnabled : l10n.fullRegionRestored);
  }

  Future<void> _cycleFingerState() async {
    final l10n = AppLocalizations.of(context)!;
    final states = OnyxPenFingerState.values;
    final next =
        states[(states.indexOf(_fingerState.value) + 1) % states.length];
    _fingerState.value = next;
    await _call(
      l10n.switchFingerState,
      (controller) => controller.setFingerTouchState(next),
      success: l10n.fingerState(next.name),
    );
  }

  Future<void> _clear() async {
    final l10n = AppLocalizations.of(context)!;
    await _call(l10n.clearScreen, (controller) => controller.clear());
    if (!mounted) return;
    _stats.value = _PenStats.empty;
    _penState.value = null;
    _writing.value = false;
    _showMessage(l10n.screenCleared);
  }

  Future<void> _toggleManualPipeline() async {
    final l10n = AppLocalizations.of(context)!;
    final manual = !_manualPipeline.value;
    _manualPipeline.value = manual;
    _inputEnabled.value = true;
    await _call(
      l10n.switchPenPipeline,
      (controller) async {
        // The app renderer keeps input enabled; the SDK takes native onTouch points and draws.
        await controller.setInputEnabled(true);
        await controller.setManualTouchCapture(manual);
      },
      success: manual ? l10n.manualPipelineHint : l10n.touchHelperPipelineHint,
    );
  }

  void _toggleInput(bool enabled) {
    _inputEnabled.value = enabled;
    _call(
      AppLocalizations.of(context)!.switchInput,
      (controller) => controller.setInputEnabled(enabled),
    );
  }

  Future<void> _showAdvancedSettings() async {
    final l10n = AppLocalizations.of(context)!;
    final surface = Theme.of(context).colorScheme.surface;
    // The native Surface is visible only with setZOrderOnTop and covers overlays over the canvas.
    // Lower it below Flutter while an overlay is open, then restore it.
    await _call(
      l10n.openPenSettings,
      (controller) => controller.setOverlayMode(true),
    );
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      sheetAnimationStyle: einkSheetAnimationStyle,
      elevation: 0,
      showDragHandle: false,
      enableDrag: false,
      backgroundColor: surface,
      builder: (context) => _AdvancedSettingsSheet(
        controller: _controller,
        settings: _settings.value,
        maxPressure: _maxPressure,
        onChanged: (next) => _settings.value = next,
      ),
    );
    await _call(
      l10n.closePenSettings,
      (controller) => controller.setOverlayMode(false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: ValueListenableBuilder<_PenStats>(
          valueListenable: _stats,
          builder: (context, stats, _) => ValueListenableBuilder<OnyxPenState?>(
            valueListenable: _penState,
            builder: (context, state, _) => Text(
              l10n.penPageTitle(stats.penActiveCount) +
                  (state == null
                      ? ''
                      : l10n.penInputSuffix(state.inputEnabled)),
            ),
          ),
        ),
        actions: [
          ValueListenableBuilder<bool>(
            valueListenable: _manualPipeline,
            builder: (context, manual, _) => IconButton(
              onPressed: _toggleManualPipeline,
              icon: Icon(manual ? Icons.gesture : Icons.edit_note),
              tooltip: manual
                  ? l10n.tooltipBackToTouchHelper
                  : l10n.tooltipSwitchToManual,
            ),
          ),
          IconButton(
            onPressed: _clear,
            icon: const Icon(Icons.delete_outline),
            tooltip: AppLocalizations.of(context)!.clearScreen,
          ),
          IconButton(
            onPressed: _computeStrokePoints,
            icon: const Icon(Icons.calculate_outlined),
            tooltip: AppLocalizations.of(context)!.tooltipComputePoints,
          ),
          IconButton(
            onPressed: _filterStrokePoints,
            icon: const Icon(Icons.timeline),
            tooltip: AppLocalizations.of(context)!.rdpFilter,
          ),
          ValueListenableBuilder<bool>(
            valueListenable: _regionsEnabled,
            builder: (context, enabled, _) => IconButton(
              onPressed: _toggleWritingRegions,
              icon: Icon(enabled ? Icons.grid_off : Icons.grid_on),
              tooltip: enabled
                  ? AppLocalizations.of(context)!.restoreFullRegion
                  : AppLocalizations.of(context)!.enableMultiRegion,
            ),
          ),
          IconButton(
            onPressed: _showPenState,
            icon: const Icon(Icons.info_outline),
            tooltip: AppLocalizations.of(context)!.touchHelperQuery,
          ),
          IconButton(
            onPressed: _cycleFingerState,
            icon: const Icon(Icons.touch_app_outlined),
            tooltip: AppLocalizations.of(context)!.switchFingerState,
          ),
          IconButton(
            onPressed: () async {
              final l10n = AppLocalizations.of(context)!;
              // Diagnostics: if strokes appear after a forced full refresh, it is a refresh issue.
              try {
                await _plugin.epd.fullRefresh();
                _showMessage(l10n.fullScreenRefreshed);
              } catch (error) {
                _showMessage(
                  l10n.fullScreenRefreshFailed(error),
                  isError: true,
                );
              }
            },
            icon: const Icon(Icons.refresh),
            tooltip: AppLocalizations.of(context)!.tooltipForceRefresh,
          ),
          IconButton(
            onPressed: _showAdvancedSettings,
            icon: const Icon(Icons.tune),
            tooltip: AppLocalizations.of(context)!.tooltipPenSettings,
          ),
        ],
      ),
      // The native SurfaceView needs setZOrderOnTop to show and covers Flutter content
      // in the same rect, so the toolbar and hints live in bottomNavigationBar.
      body: SizedBox.expand(child: _penView),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ValueListenableBuilder<_PenStats>(
            valueListenable: _stats,
            builder: (context, stats, _) => ValueListenableBuilder<bool>(
              valueListenable: _manualPipeline,
              builder: (context, manual, _) {
                if (stats.strokeCount != 0) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                  child: Text(
                    manual
                        ? AppLocalizations.of(context)!.manualPipelineBody
                        : AppLocalizations.of(context)!.penWritingHint,
                    style: const TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                );
              },
            ),
          ),
          _PenToolbar(
            collapsed: _toolbarCollapsed,
            style: _style,
            width: _width,
            inputEnabled: _inputEnabled,
            stats: _stats,
            onToggleCollapsed: () =>
                _toolbarCollapsed.value = !_toolbarCollapsed.value,
            onStyleChanged: (style) {
              _style.value = style;
              _call(
                AppLocalizations.of(context)!.switchPenStyle,
                (controller) => controller.setStyle(style),
              );
            },
            // Dragging updates local values only; release sends the final width to native.
            onWidthCommit: (width) {
              _call(
                AppLocalizations.of(context)!.setPenWidth,
                (controller) => controller.setStrokeWidth(width),
              );
            },
            onToggleInput: _toggleInput,
          ),
        ],
      ),
    );
  }
}

class _PenToolbar extends StatelessWidget {
  const _PenToolbar({
    required this.collapsed,
    required this.style,
    required this.width,
    required this.inputEnabled,
    required this.stats,
    required this.onToggleCollapsed,
    required this.onStyleChanged,
    required this.onWidthCommit,
    required this.onToggleInput,
  });

  final ValueListenable<bool> collapsed;
  final ValueListenable<OnyxPenStyle> style;
  // Slider dragging needs writes, so use ValueNotifier rather than a read-only interface.
  final ValueNotifier<double> width;
  final ValueListenable<bool> inputEnabled;
  final ValueListenable<_PenStats> stats;
  final VoidCallback onToggleCollapsed;
  final ValueChanged<OnyxPenStyle> onStyleChanged;
  final ValueChanged<double> onWidthCommit;
  final ValueChanged<bool> onToggleInput;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
          child: ValueListenableBuilder<bool>(
            valueListenable: collapsed,
            builder: (context, isCollapsed, _) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onToggleCollapsed,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 4,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isCollapsed ? Icons.expand_less : Icons.expand_more,
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          AppLocalizations.of(context)!.toolbar,
                          style: theme.textTheme.labelLarge,
                        ),
                        const Spacer(),
                        ValueListenableBuilder<_PenStats>(
                          valueListenable: stats,
                          builder: (context, value, _) {
                            final last = value.lastStroke;
                            final suffix = last == null
                                ? ''
                                : '${l10n.lastStrokePoints(last.points.length)}'
                                      '${last.isEraser ? l10n.eraserSuffix : ''}';
                            final live = value.livePoints > 0
                                ? l10n.writingPoints(value.livePoints)
                                : '';
                            return Text(
                              '${l10n.strokePointStats(value.strokeCount, value.pointCount)}'
                              '$live$suffix',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                if (!isCollapsed) ...[
                  ValueListenableBuilder<OnyxPenStyle>(
                    valueListenable: style,
                    builder: (context, currentStyle, _) => SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: OnyxPenStyle.values.map((value) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(value.name),
                              visualDensity: VisualDensity.compact,
                              selected: currentStyle == value,
                              onSelected: (_) => onStyleChanged(value),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      const SizedBox(width: 4),
                      Text(
                        AppLocalizations.of(context)!.penWidth,
                        style: theme.textTheme.labelMedium,
                      ),
                      Expanded(
                        child: ValueListenableBuilder<double>(
                          valueListenable: width,
                          builder: (context, currentWidth, _) => Slider(
                            value: currentWidth.clamp(1, 12),
                            min: 1,
                            max: 12,
                            divisions: 11,
                            label: currentWidth.round().toString(),
                            onChanged: (value) {
                              width.value = value;
                            },
                            onChangeEnd: onWidthCommit,
                          ),
                        ),
                      ),
                      ValueListenableBuilder<double>(
                        valueListenable: width,
                        builder: (context, currentWidth, _) => SizedBox(
                          width: 24,
                          child: Text(
                            currentWidth.round().toString(),
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                      ValueListenableBuilder<bool>(
                        valueListenable: inputEnabled,
                        builder: (context, enabled, _) => IconButton(
                          onPressed: () => onToggleInput(!enabled),
                          icon: Icon(enabled ? Icons.edit : Icons.block),
                          tooltip: enabled
                              ? AppLocalizations.of(context)!.pauseWriting
                              : AppLocalizations.of(context)!.resumeWriting,
                          color: enabled ? null : theme.colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdvancedSettingsSheet extends StatefulWidget {
  const _AdvancedSettingsSheet({
    required this.controller,
    required this.settings,
    required this.maxPressure,
    required this.onChanged,
  });

  final OnyxPenController? controller;
  final _PenSettings settings;
  final ValueListenable<double> maxPressure;
  final ValueChanged<_PenSettings> onChanged;

  @override
  State<_AdvancedSettingsSheet> createState() => _AdvancedSettingsSheetState();
}

class _AdvancedSettingsSheetState extends State<_AdvancedSettingsSheet> {
  late _PenSettings _current = widget.settings;

  /// Settings rebuild only the dialog and write the snapshot back without rebuilding the page.
  Future<void> _update(
    _PenSettings next,
    String label,
    Future<void> Function(OnyxPenController controller) action,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _current = next);
    widget.onChanged(next);
    final controller = widget.controller;
    if (controller == null) return;
    try {
      await action(controller);
    } catch (error) {
      if (mounted) {
        DemoResultScope.report(
          context,
          l10n.penActionFailed(label, error),
          isError: true,
        );
      }
    }
  }

  void _set(
    _PenSettings next,
    String label,
    Future<void> Function(OnyxPenController controller) action,
  ) {
    _update(next, label, action);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppLocalizations.of(context)!.tooltipPenSettings,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              AppLocalizations.of(context)!.penSettingsHint,
              style: theme.textTheme.bodySmall,
            ),
            const Divider(height: 24),
            const SizedBox(height: 8),
            EinkSwitchTile(
              title: Text(AppLocalizations.of(context)!.fingerTouchProtection),
              subtitle: Text(
                AppLocalizations.of(context)!.fingerTouchProtectionHint,
              ),
              value: _current.disableFingerTouchWhileWriting,
              onChanged: (value) => _set(
                _current.copyWith(disableFingerTouchWhileWriting: value),
                AppLocalizations.of(context)!.setFingerTouchProtection,
                (controller) =>
                    controller.setDisableFingerTouchWhileWriting(value),
              ),
            ),
            EinkSwitchTile(
              title: Text(AppLocalizations.of(context)!.autoPause),
              subtitle: Text(AppLocalizations.of(context)!.autoPauseHint),
              value: _current.autoPauseEnabled,
              onChanged: (value) => _set(
                _current.copyWith(autoPauseEnabled: value),
                AppLocalizations.of(context)!.setAutoPause,
                (controller) => controller.setAutoPauseEnabled(value),
              ),
            ),
            EinkSwitchTile(
              title: Text(AppLocalizations.of(context)!.systemRender),
              subtitle: Text(AppLocalizations.of(context)!.systemRenderHint),
              value: _current.rawRenderEnabled,
              onChanged: (value) => _set(
                _current.copyWith(rawRenderEnabled: value),
                AppLocalizations.of(context)!.setSystemRender,
                (controller) => controller.setRawRenderEnabled(value),
              ),
            ),
            EinkSwitchTile(
              title: Text(AppLocalizations.of(context)!.fingerWriting),
              subtitle: Text(AppLocalizations.of(context)!.fingerWritingHint),
              value: _current.fingerTouchEnabled,
              onChanged: (value) => _set(
                _current.copyWith(fingerTouchEnabled: value),
                AppLocalizations.of(context)!.setFingerWriting,
                (controller) => controller.setFingerTouchEnabled(value),
              ),
            ),
            EinkSwitchTile(
              title: Text(AppLocalizations.of(context)!.moveEraser),
              subtitle: Text(AppLocalizations.of(context)!.moveEraserHint),
              value: _current.moveEraserEnabled,
              onChanged: (value) => _set(
                _current.copyWith(moveEraserEnabled: value),
                AppLocalizations.of(context)!.setMoveEraser,
                (controller) => controller.setMoveEraserEnabled(value),
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppLocalizations.of(context)!.regionMode),
              trailing: SegmentedButton<OnyxPenRegionMode>(
                segments: OnyxPenRegionMode.values
                    .map(
                      (mode) =>
                          ButtonSegment(value: mode, label: Text(mode.name)),
                    )
                    .toList(),
                selected: {_current.regionMode},
                onSelectionChanged: (selection) {
                  final mode = selection.first;
                  _set(
                    _current.copyWith(regionMode: mode),
                    AppLocalizations.of(context)!.setRegionMode,
                    (controller) => controller.setRegionMode(mode),
                  );
                },
              ),
            ),
            EinkSwitchTile(
              title: Text(AppLocalizations.of(context)!.penUpRefresh),
              subtitle: Text(AppLocalizations.of(context)!.penUpRefreshHint),
              value: _current.penUpRefreshEnabled,
              onChanged: (value) => _set(
                _current.copyWith(penUpRefreshEnabled: value),
                AppLocalizations.of(context)!.setPenUpRefresh,
                (controller) => controller.setPenUpRefresh(
                  enabled: value,
                  timeMs: _current.penUpRefreshTimeMs,
                ),
              ),
            ),
            if (_current.penUpRefreshEnabled)
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Row(
                  children: [
                    Text(
                      AppLocalizations.of(context)!.refreshInterval,
                      style: theme.textTheme.bodyMedium,
                    ),
                    Expanded(
                      child: Slider(
                        value: _current.penUpRefreshTimeMs.toDouble().clamp(
                          100,
                          1200,
                        ),
                        min: 100,
                        max: 1200,
                        divisions: 11,
                        label: '${_current.penUpRefreshTimeMs} ms',
                        // Dragging updates the dialog only; release commits one native call.
                        onChanged: (value) {
                          final next = _current.copyWith(
                            penUpRefreshTimeMs: value.round(),
                          );
                          setState(() => _current = next);
                          widget.onChanged(next);
                        },
                        onChangeEnd: (value) => _update(
                          _current.copyWith(penUpRefreshTimeMs: value.round()),
                          AppLocalizations.of(context)!.setRefreshInterval,
                          (controller) => controller.setPenUpRefresh(
                            enabled: _current.penUpRefreshEnabled,
                            timeMs: value.round(),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 56,
                      child: Text(
                        '${_current.penUpRefreshTimeMs} ms',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(height: 24),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppLocalizations.of(context)!.moduleDeviceInfoTitle),
              subtitle: ValueListenableBuilder<double>(
                valueListenable: widget.maxPressure,
                builder: (context, pressure, _) => Text(
                  AppLocalizations.of(context)!
                      .maxPressure(pressure.toStringAsFixed(2)),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
