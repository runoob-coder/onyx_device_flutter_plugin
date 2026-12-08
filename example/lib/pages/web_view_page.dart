import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

import 'package:onyx_device_plugin/onyx_device_plugin.dart';

import '../widgets/common.dart';

class WebViewPage extends StatefulWidget {
  const WebViewPage({super.key});

  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  final _urlController = TextEditingController(text: 'https://flutter.dev');
  OnyxWebViewController? _controller;
  bool _contrastOptimize = true;
  bool _penEnabled = false;
  final bool _javaScriptEnabled = true;
  OnyxPenStyle _penStyle = OnyxPenStyle.pencil;
  double _penWidth = 3;
  int _strokeCount = 0;
  int _eraserStrokeCount = 0;
  String _url = 'https://flutter.dev';

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _onStroke(OnyxPenStroke stroke) {
    if (!mounted) return;
    setState(() {
      _strokeCount++;
      if (stroke.isEraser) _eraserStrokeCount++;
    });
    final l10n = AppLocalizations.of(context)!;
    DemoResultScope.report(
      context,
      stroke.isEraser
          ? l10n.receivedErasePoints(stroke.points.length)
          : l10n.receivedStrokePoints(stroke.points.length),
    );
  }

  void _onPenExitRequested() {
    if (!mounted) return;
    setState(() => _penEnabled = false);
    DemoResultScope.report(
      context,
      AppLocalizations.of(context)!.webExitRequested,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.moduleWebViewTitle),
        actions: [
          IconButton(
            onPressed: () async {
              final l10n = AppLocalizations.of(context)!;
              if (await _controller?.canGoBack() != true) {
                if (!context.mounted) return;
                DemoResultScope.report(context, l10n.noBackPage);
                return;
              }
              await _controller?.goBack();
            },
            icon: const Icon(Icons.arrow_back),
            tooltip: AppLocalizations.of(context)!.back,
          ),
          IconButton(
            onPressed: () async {
              await _controller?.reload();
            },
            icon: const Icon(Icons.refresh),
            tooltip: AppLocalizations.of(context)!.refresh,
          ),
          IconButton(
            onPressed: () async {
              final url = _urlController.text.trim();
              if (url.isEmpty) return;
              setState(() => _url = url);
              await _controller?.loadUrl(url);
            },
            icon: const Icon(Icons.open_in_browser_outlined),
            tooltip: AppLocalizations.of(context)!.load,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: LabeledField(
              label: AppLocalizations.of(context)!.url,
              controller: _urlController,
              keyboardType: TextInputType.url,
            ),
          ),
          SwitchRow(
            title: AppLocalizations.of(context)!.webContrast,
            description: AppLocalizations.of(context)!.webContrastHint,
            value: _contrastOptimize,
            onChanged: (value) async {
              setState(() => _contrastOptimize = value);
              await _controller?.setContrastOptimize(value);
            },
          ),
          SwitchRow(
            title: AppLocalizations.of(context)!.webPenWriting,
            description:
                l10n.webStrokeStats(_strokeCount) +
                l10n.webEraserStats(_eraserStrokeCount),
            value: _penEnabled,
            onChanged: (value) async {
              setState(() => _penEnabled = value);
              await _controller?.setPenEnabled(value);
            },
          ),
          if (_penEnabled)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  Text(l10n.penStyle, style: theme.textTheme.labelMedium),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: OnyxPenStyle.values.map((style) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(style.name),
                              visualDensity: VisualDensity.compact,
                              selected: _penStyle == style,
                              onSelected: (_) async {
                                setState(() => _penStyle = style);
                                await _controller?.setPenStyle(style);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ActionButton(
                    label: AppLocalizations.of(context)!.clearScreen,
                    dense: true,
                    onPressed: () async {
                      await _controller?.clearPen();
                      setState(() => _strokeCount = 0);
                      return null;
                    },
                  ),
                ],
              ),
            ),
          if (_penEnabled)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: LabeledSlider(
                label: AppLocalizations.of(context)!.penWidth,
                value: _penWidth,
                max: 20,
                onChanged: (value) async {
                  setState(() => _penWidth = value);
                  await _controller?.setPenWidth(value);
                },
              ),
            ),
          const Divider(height: 1),
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: BoxDecoration(
                border: Border.all(color: theme.dividerColor),
                borderRadius: BorderRadius.circular(8),
              ),
              clipBehavior: Clip.antiAlias,
              child: OnyxWebView(
                key: ValueKey(_url),
                initialUrl: _url,
                contrastOptimize: _contrastOptimize,
                javaScriptEnabled: _javaScriptEnabled,
                penEnabled: _penEnabled,
                initialPenStyle: _penStyle,
                initialPenWidth: _penWidth,
                onViewCreated: (controller) {
                  _controller = controller;
                },
                onStroke: _onStroke,
                onPenExitRequested: _onPenExitRequested,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
