import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_exception.dart';
import '../../core/design_system.dart';
import '../../core/providers.dart';
import '../../data/settings_store.dart';
import '../../domain/local_date.dart';
import '../../domain/models.dart';
import '../../domain/policies.dart';

final class ItemFormScreen extends ConsumerStatefulWidget {
  const ItemFormScreen({this.existing, super.key});

  final ItemBundle? existing;

  @override
  ConsumerState<ItemFormScreen> createState() => _ItemFormScreenState();
}

final class _ItemFormScreenState extends ConsumerState<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  late final String _itemId;
  late final DateTime _createdAt;
  ItemCategory _category = ItemCategory.document;
  LocalDate? _expiryDate;
  LocalDate? _startDate;
  late Set<int> _reminderOffsets;
  late List<Attachment> _attachments;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _itemId =
        existing?.item.id ??
        DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    _createdAt = existing?.item.createdAt ?? DateTime.now().toUtc();
    _titleController.text = existing?.item.title ?? '';
    _notesController.text = existing?.item.notes ?? '';
    _category = existing?.item.category ?? ItemCategory.document;
    _expiryDate = existing?.item.expiryDate;
    _startDate = existing?.item.startDate;
    _reminderOffsets =
        existing?.reminders.map((value) => value.offsetDays).toSet() ??
        ref.read(settingsProvider).defaultReminderOffsets.toSet();
    _attachments = [...?existing?.attachments];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.existing == null ? 'Add item' : 'Edit item'),
    ),
    body: SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            TextFormField(
              controller: _titleController,
              autofocus: widget.existing == null,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Passport or Laptop warranty',
                prefixIcon: Icon(Icons.title),
              ),
              validator: validateTitle,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<ItemCategory>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: [
                for (final category in ItemCategory.values)
                  DropdownMenuItem(
                    value: category,
                    child: Text(category.label),
                  ),
              ],
              onChanged: (value) =>
                  setState(() => _category = value ?? _category),
            ),
            const SizedBox(height: AppSpacing.md),
            _DateField(
              label: 'Expiry date',
              value: _expiryDate,
              isRequired: true,
              onTap: () => _selectDate(isExpiry: true),
              onClear: null,
            ),
            const SizedBox(height: AppSpacing.md),
            _DateField(
              label: 'Purchase / start date (optional)',
              value: _startDate,
              onTap: () => _selectDate(isExpiry: false),
              onClear: _startDate == null
                  ? null
                  : () => setState(() => _startDate = null),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Reminders', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Delivered around 9:00 AM. Android may delay inexact reminders to protect battery.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final offset in const [30, 14, 7, 1, 0])
                  FilterChip(
                    selected: _reminderOffsets.contains(offset),
                    label: Text(
                      offset == 0 ? 'On expiry day' : '$offset days before',
                    ),
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _reminderOffsets.add(offset);
                      } else {
                        _reminderOffsets.remove(offset);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Attachments',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Add photo',
                  onPressed: _saving
                      ? null
                      : () => _pickAttachment(image: true),
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                ),
                IconButton(
                  tooltip: 'Add document',
                  onPressed: _saving
                      ? null
                      : () => _pickAttachment(image: false),
                  icon: const Icon(Icons.attach_file),
                ),
              ],
            ),
            Text(
              'Selected files are copied into private app storage. Up to 25 MB each.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (_attachments.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              for (final attachment in _attachments)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    attachment.mimeType.startsWith('image/')
                        ? Icons.image_outlined
                        : Icons.description_outlined,
                  ),
                  title: Text(
                    attachment.displayName,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(_formatBytes(attachment.sizeBytes)),
                  trailing: IconButton(
                    tooltip: 'Remove attachment',
                    onPressed: () => _removeAttachment(attachment),
                    icon: const Icon(Icons.close),
                  ),
                ),
            ],
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _notesController,
              minLines: 3,
              maxLines: 6,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.notes),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: _saving ? null : _submit,
              icon: _saving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(_saving ? 'Saving…' : 'Save item'),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    ),
  );

  Future<void> _selectDate({required bool isExpiry}) async {
    final now = DateTime.now();
    final current =
        (isExpiry ? _expiryDate : _startDate)?.asLocalDateTime ?? now;
    final selected = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year + 100),
      helpText: isExpiry ? 'Select expiry date' : 'Select start date',
    );
    if (selected == null || !mounted) return;
    setState(() {
      if (isExpiry) {
        _expiryDate = LocalDate.fromDateTime(selected);
      } else {
        _startDate = LocalDate.fromDateTime(selected);
      }
    });
  }

  Future<void> _pickAttachment({required bool image}) async {
    try {
      final store = ref.read(attachmentStoreProvider);
      final attachment = image
          ? await store.pickImage(_itemId)
          : await store.pickDocument(_itemId);
      if (attachment != null && mounted) {
        setState(() => _attachments.add(attachment));
      }
    } on AppException catch (error) {
      _showMessage(error.message);
    } catch (_) {
      _showMessage('The attachment picker could not be opened.');
    }
  }

  Future<void> _removeAttachment(Attachment attachment) async {
    setState(
      () => _attachments.removeWhere((value) => value.id == attachment.id),
    );
    if (!(widget.existing?.attachments ?? const <Attachment>[]).any(
      (value) => value.id == attachment.id,
    )) {
      await ref.read(attachmentStoreProvider).delete(attachment);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_expiryDate == null) {
      _showMessage('Choose an expiry date.');
      return;
    }
    if (_startDate != null && _startDate!.compareTo(_expiryDate!) > 0) {
      _showMessage('The start date must not be after the expiry date.');
      return;
    }
    setState(() => _saving = true);
    final now = DateTime.now().toUtc();
    final item = ExpiryItem(
      id: _itemId,
      title: _titleController.text.trim(),
      category: _category,
      expiryDate: _expiryDate!,
      startDate: _startDate,
      notes: _notesController.text.trim(),
      isArchived: widget.existing?.item.isArchived ?? false,
      createdAt: _createdAt,
      updatedAt: now,
    );
    final reminders = _reminderOffsets.map((offset) {
      final id = '${item.id}_$offset';
      return Reminder(
        id: id,
        itemId: item.id,
        offsetDays: offset,
        hour: 9,
        minute: 0,
        enabled: true,
        notificationId: stableNotificationId(id),
      );
    }).toList();
    try {
      final allowed = await ref
          .read(itemsProvider.notifier)
          .save(
            ItemBundle(
              item: item,
              reminders: reminders,
              attachments: _attachments,
            ),
          );
      if (!mounted) return;
      if (!allowed && reminders.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Item saved. Notifications are off; enable them in system settings for reminders.',
            ),
          ),
        );
      }
      Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        _showMessage('The item could not be saved. Try again.');
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

final class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
    required this.onClear,
    this.isRequired = false,
  });
  final String label;
  final LocalDate? value;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  final bool isRequired;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label:
        '$label${isRequired ? ' required' : ''}: ${value?.format() ?? 'not selected'}',
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.control),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.event_outlined),
          suffixIcon: onClear == null
              ? const Icon(Icons.chevron_right)
              : IconButton(
                  tooltip: 'Clear date',
                  onPressed: onClear,
                  icon: const Icon(Icons.close),
                ),
        ),
        child: Text(value?.format('EEEE, d MMMM y') ?? 'Choose a date'),
      ),
    ),
  );
}

String _formatBytes(int value) {
  if (value < 1024) return '$value B';
  if (value < 1024 * 1024) return '${(value / 1024).toStringAsFixed(1)} KB';
  return '${(value / (1024 * 1024)).toStringAsFixed(1)} MB';
}
