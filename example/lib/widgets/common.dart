import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Result of one plugin call, exposed to integration tests; no SnackBar.
class DemoResult {
  const DemoResult(this.message, {this.isError = false});

  final String message;
  final bool isError;
}

typedef DemoResultNotifier = ValueNotifier<DemoResult?>;

/// Passes the latest call result to listeners; the app shows no result bar, but tests use this scope.
class DemoResultScope extends InheritedNotifier<DemoResultNotifier> {
  const DemoResultScope({
    super.key,
    required DemoResultNotifier notifier,
    required super.child,
  }) : super(notifier: notifier);

  /// No dependency is registered, so result updates do not rebuild the caller widgets.
  static DemoResultNotifier? maybeOf(BuildContext context) {
    final element = context
        .getElementForInheritedWidgetOfExactType<DemoResultScope>();
    return (element?.widget as DemoResultScope?)?.notifier;
  }

  static void report(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    maybeOf(context)?.value = DemoResult(message, isError: isError);
  }
}

/// Static result bar: solid color plus 1px outline, no shadow or animation; test only.
class DemoResultBar extends StatelessWidget {
  const DemoResultBar({super.key, required this.result, required this.onClear});

  final DemoResult result;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = result.isError
        ? theme.colorScheme.error
        : theme.colorScheme.primary;
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(top: BorderSide(color: color)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Icon(
              result.isError ? Icons.error_outline : Icons.check_circle_outline,
              size: 18,
              color: color,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SelectableText(
                result.message,
                style: theme.textTheme.bodySmall?.copyWith(color: color),
              ),
            ),
            Semantics(
              button: true,
              label: AppLocalizations.of(context)!.clearResult,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onClear,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(Icons.close, size: 16, color: color),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Static loading indicator instead of a spinning CircularProgressIndicator.
class EinkLoadingText extends StatelessWidget {
  const EinkLoadingText(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }
}

/// Static switch: no thumb movement, ripple or shadow; only On/Off text.
class EinkSwitch extends StatelessWidget {
  const EinkSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = !enabled
        ? theme.disabledColor
        : (value ? theme.colorScheme.primary : theme.colorScheme.outline);
    return Semantics(
      toggled: value,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged(!value) : null,
        child: Container(
          width: 56,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: color),
            borderRadius: BorderRadius.circular(2),
            color: value ? color.withValues(alpha: 0.10) : null,
          ),
          child: Text(
            value
                ? AppLocalizations.of(context)!.switchOn
                : AppLocalizations.of(context)!.switchOff,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

/// A titled card used to group one feature module on a demo page.
class FeatureCard extends StatelessWidget {
  const FeatureCard({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.children = const <Widget>[],
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle case final subtitle?)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            subtitle,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
            if (children.isNotEmpty) ...[
              const SizedBox(height: 8),
              ...children,
            ],
          ],
        ),
      ),
    );
  }
}

/// A key/value row used for read-only device information.
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(label, style: theme.textTheme.bodySmall),
          ),
          Expanded(
            child: SelectableText(
              value.isEmpty ? '-' : value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A banner that reports the result of the last plugin call.
class ResultBanner extends StatelessWidget {
  const ResultBanner({super.key, required this.message, this.isError = false});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    if (message.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final color = isError ? theme.colorScheme.error : theme.colorScheme.primary;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.45)),
        color: color.withValues(alpha: 0.08),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SelectableText(
              message,
              style: theme.textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// A button that runs an async plugin call and surfaces the outcome.
class ActionButton extends StatefulWidget {
  const ActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.dense = false,
  });

  final String label;
  final IconData? icon;
  final Future<String?> Function() onPressed;
  final bool dense;

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> {
  bool _running = false;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: _running ? null : _run,
      icon: Icon(
        _running
            ? Icons.more_horiz
            : (widget.icon ?? Icons.play_arrow_outlined),
        size: 18,
      ),
      label: Text(
        _running
            ? AppLocalizations.of(context)!.actionRunning(widget.label)
            : widget.label,
      ),
      style: widget.dense
          ? FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              visualDensity: VisualDensity.compact,
            )
          : null,
    );
  }

  Future<void> _run() async {
    setState(() => _running = true);
    String? message;
    Object? error;
    try {
      message = await widget.onPressed();
    } catch (e) {
      error = e;
    }
    if (!mounted) return;
    setState(() => _running = false);
    final l10n = AppLocalizations.of(context)!;
    DemoResultScope.report(
      context,
      error != null
          ? l10n.actionFailed(widget.label, error)
          : (message == null || message.isEmpty
                ? l10n.actionSucceeded(widget.label)
                : l10n.actionResult(widget.label, message)),
      isError: error != null,
    );
  }
}

/// A horizontal row of buttons that wraps on small screens.
class ButtonRow extends StatelessWidget {
  const ButtonRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 8, runSpacing: 4, children: children);
  }
}

/// A labeled slider used by the front light and pen demos.
class LabeledSlider extends StatelessWidget {
  const LabeledSlider({
    super.key,
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
    this.enabled = true,
  });

  final String label;
  final double value;
  final double max;
  final ValueChanged<double> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(label, style: theme.textTheme.bodyMedium),
            const Spacer(),
            Text(
              '${value.round()} / ${max.round()}',
              style: theme.textTheme.bodySmall?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(0, max),
          max: max <= 0 ? 1 : max,
          divisions: max <= 0 ? 1 : max.round(),
          onChanged: enabled ? onChanged : null,
        ),
      ],
    );
  }
}

/// Same shape as SwitchListTile, but uses the static switch and no InkWell ripple.
class EinkSwitchTile extends StatelessWidget {
  const EinkSwitchTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final Widget title;
  final Widget? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sub = subtitle;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                DefaultTextStyle(
                  style: theme.textTheme.bodyMedium ?? const TextStyle(),
                  child: title,
                ),
                if (sub != null)
                  DefaultTextStyle(
                    style: theme.textTheme.bodySmall ?? const TextStyle(),
                    child: sub,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          EinkSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

/// A switch row with a title and optional description.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.description,
  });

  final String title;
  final String? description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return EinkSwitchTile(
      title: Text(title),
      subtitle: description == null ? null : Text(description!),
      value: value,
      onChanged: onChanged,
    );
  }
}

/// A text field with a label used for keyword / file path inputs.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      // Keep the cursor solid; no blinking on E-ink.
      cursorOpacityAnimates: false,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        // Keep labels at the top edge; no float-on-focus animation.
        floatingLabelBehavior: FloatingLabelBehavior.always,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
    );
  }
}

/// An empty-state placeholder for pages whose feature is unsupported.
class UnsupportedNotice extends StatelessWidget {
  const UnsupportedNotice({super.key, required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            Icons.info_outline,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 8),
          Text(reason, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
