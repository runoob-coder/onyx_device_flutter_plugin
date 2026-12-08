import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

import 'package:onyx_device_plugin/onyx_device_plugin.dart';

import '../widgets/common.dart';

class ContentPage extends StatefulWidget {
  const ContentPage({super.key});

  @override
  State<ContentPage> createState() => _ContentPageState();
}

class _ContentPageState extends State<ContentPage> {
  static const _plugin = OnyxDevicePlugin();

  final _keywordController = TextEditingController(text: 'book');
  final _pathController = TextEditingController();

  OnyxDictionaryResult? _dictionaryResult;
  String? _readingProgress;
  bool _querying = false;

  @override
  void dispose() {
    _keywordController.dispose();
    _pathController.dispose();
    super.dispose();
  }

  Future<void> _queryDictionary() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _querying = true);
    try {
      final result = await _plugin.dictionary.query(_keywordController.text);
      if (!mounted) return;
      setState(() => _dictionaryResult = result);
    } catch (e) {
      if (!mounted) return;
      DemoResultScope.report(
        context,
        l10n.dictionaryQueryFailed(e),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _querying = false);
    }
  }

  String _dictionaryStateText(AppLocalizations l10n) {
    // Keep in sync with DictionaryQuery status constants.
    final states = <int, String>{
      0: l10n.dictStatusSuccess,
      1: l10n.dictParamError,
      2: l10n.dictQueryFailed,
      3: l10n.dictNoData,
      4: l10n.dictLoading,
      5: l10n.dictError,
    };
    return states[_dictionaryResult?.state ?? 0] ?? l10n.dictUnknown;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.moduleContentTitle),
      ),
      body: ListView(
        children: [
          FeatureCard(
            title: AppLocalizations.of(context)!.dictionaryQuery,
            subtitle: AppLocalizations.of(context)!.dictionaryHint,
            children: [
              LabeledField(
                label: AppLocalizations.of(context)!.keyword,
                controller: _keywordController,
                hint: AppLocalizations.of(context)!.keywordHint,
              ),
              const SizedBox(height: 8),
              ButtonRow(
                children: [
                  ActionButton(
                    label: _querying
                        ? AppLocalizations.of(context)!.querying
                        : AppLocalizations.of(context)!.query,
                    icon: Icons.search,
                    dense: true,
                    onPressed: () async {
                      await _queryDictionary();
                      return _dictionaryStateText(l10n);
                    },
                  ),
                ],
              ),
              if (_dictionaryResult != null) ...[
                const Divider(height: 20),
                Text(
                  _dictionaryStateText(l10n),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 4),
                for (final entry in _dictionaryResult!.entries)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.dictionaryName.isEmpty
                              ? entry.keyword
                              : entry.dictionaryName,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        SelectableText(
                          entry.explanation.isEmpty
                              ? AppLocalizations.of(context)!.noDefinition
                              : entry.explanation,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
          FeatureCard(
            title: AppLocalizations.of(context)!.screenSaverSection,
            subtitle: AppLocalizations.of(context)!.screenSaverHint,
            children: [
              LabeledField(
                label: AppLocalizations.of(context)!.imagePath,
                controller: _pathController,
                hint: '/sdcard/xxx.png',
              ),
              const SizedBox(height: 8),
              ButtonRow(
                children: [
                  ActionButton(
                    label: AppLocalizations.of(context)!.setAsScreenSaver,
                    icon: Icons.wallpaper_outlined,
                    dense: true,
                    onPressed: () async {
                      final l10n = AppLocalizations.of(context)!;
                      final ok = await _plugin.screenResource.setImage(
                        OnyxScreenResource.screensaver,
                        _pathController.text,
                      );
                      return ok ? l10n.setOk : l10n.setFailed;
                    },
                  ),
                  ActionButton(
                    label: AppLocalizations.of(context)!.setAsShutdownImage,
                    icon: Icons.power_settings_new_outlined,
                    dense: true,
                    onPressed: () async {
                      final l10n = AppLocalizations.of(context)!;
                      final ok = await _plugin.screenResource.setImage(
                        OnyxScreenResource.shutdown,
                        _pathController.text,
                      );
                      return ok ? l10n.setOk : l10n.setFailed;
                    },
                  ),
                  ActionButton(
                    label: AppLocalizations.of(context)!.setAsWallpaper,
                    icon: Icons.image_outlined,
                    dense: true,
                    onPressed: () async {
                      final l10n = AppLocalizations.of(context)!;
                      final ok = await _plugin.screenResource.setImage(
                        OnyxScreenResource.wallpaper,
                        _pathController.text,
                      );
                      return ok ? l10n.setOk : l10n.setFailed;
                    },
                  ),
                ],
              ),
            ],
          ),
          FeatureCard(
            title: AppLocalizations.of(context)!.readerSection,
            subtitle: AppLocalizations.of(context)!.readerHint,
            children: [
              LabeledField(
                label: AppLocalizations.of(context)!.bookPath,
                controller: _pathController,
                hint: '/sdcard/Books/xxx.epub',
              ),
              const SizedBox(height: 8),
              ButtonRow(
                children: [
                  ActionButton(
                    label: AppLocalizations.of(context)!.openBook,
                    icon: Icons.menu_book_outlined,
                    dense: true,
                    onPressed: () async {
                      await _plugin.reader.openBook(_pathController.text);
                      return null;
                    },
                  ),
                  ActionButton(
                    label: AppLocalizations.of(context)!.queryProgress,
                    icon: Icons.bookmark_outline,
                    dense: true,
                    onPressed: () async {
                      final progress = await _plugin.reader.queryProgress(
                        _pathController.text,
                      );
                      if (!mounted) return null;
                      setState(() => _readingProgress = progress);
                      return progress.isEmpty
                          ? l10n.noReadingRecord
                          : l10n.progress(progress);
                    },
                  ),
                  ActionButton(
                    label: AppLocalizations.of(context)!.restartReader,
                    icon: Icons.restart_alt_outlined,
                    dense: true,
                    onPressed: () async {
                      final l10n = AppLocalizations.of(context)!;
                      await _plugin.reader.restartReaderProcess();
                      return l10n.restartRequested;
                    },
                  ),
                ],
              ),
              if (_readingProgress != null && _readingProgress!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(l10n.readingProgress(_readingProgress ?? '')),
                ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
