import 'package:flutter/material.dart';

import '../../core/design/app_theme.dart';
import '../../core/network/network_models.dart';

class PageContainer extends StatelessWidget {
  const PageContainer({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 960),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: child,
      ),
    ),
  );
}

class StatusRow extends StatelessWidget {
  const StatusRow({
    required this.icon,
    required this.label,
    required this.value,
    this.tone,
    super.key,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? tone;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label: $value',
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: tone ?? Theme.of(context).colorScheme.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: SelectableText(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: tone,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class DiagnosticStatusRow extends StatelessWidget {
  const DiagnosticStatusRow({required this.check, super.key});
  final DiagnosticCheck check;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, color) = switch (check.outcome) {
      CheckOutcome.pending => (Icons.radio_button_unchecked, scheme.outline),
      CheckOutcome.running => (Icons.sync, scheme.primary),
      CheckOutcome.success => (
        Icons.check_circle_outline,
        Colors.green.shade700,
      ),
      CheckOutcome.warning => (
        Icons.warning_amber_rounded,
        Colors.orange.shade800,
      ),
      CheckOutcome.failure => (Icons.error_outline, scheme.error),
      CheckOutcome.stale => (Icons.change_circle_outlined, scheme.outline),
    };
    return Semantics(
      label: '${check.label}, ${check.outcome.name}, ${check.detail ?? ''}',
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: check.outcome == CheckOutcome.running
            ? SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: color,
                ),
              )
            : Icon(icon, color: color),
        title: Text(check.label),
        subtitle: check.detail == null ? null : Text(check.detail!),
      ),
    );
  }
}

String formatLocalDate(DateTime utc) {
  final value = utc.toLocal();
  String two(int number) => number.toString().padLeft(2, '0');
  return '${value.year}-${two(value.month)}-${two(value.day)} ${two(value.hour)}:${two(value.minute)}';
}
