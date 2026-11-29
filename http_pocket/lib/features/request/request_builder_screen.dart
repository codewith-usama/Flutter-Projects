import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/http/auth_header.dart';
import '../../core/http/curl_codec.dart';
import '../../core/http/http_failure.dart';
import '../../core/http/models.dart';
import '../../core/http/request_preparer.dart';
import '../../core/security/secret_redactor.dart';
import '../../core/theme/app_theme.dart';
import '../workspace/workspace_controller.dart';

class RequestBuilderScreen extends ConsumerStatefulWidget {
  const RequestBuilderScreen({
    required this.workspace,
    required this.onOpenSettings,
    super.key,
  });

  final WorkspaceState workspace;
  final VoidCallback onOpenSettings;

  @override
  ConsumerState<RequestBuilderScreen> createState() =>
      _RequestBuilderScreenState();
}

class _RequestBuilderScreenState extends ConsumerState<RequestBuilderScreen> {
  var _tab = 0;
  final _bearer = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();

  WorkspaceController get _controller => ref.read(workspaceProvider.notifier);

  @override
  void dispose() {
    _bearer.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final workspace = widget.workspace;
    final draft = workspace.draft;
    return SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.all(AppTheme.space4),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _RequestToolbar(
                    onNew: _controller.newDraft,
                    onImport: _importCurl,
                    onExport: _exportCurl,
                  ),
                  const SizedBox(height: AppTheme.space3),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxWidth < 660;
                      final method = DropdownButtonFormField<String>(
                        initialValue:
                            RequestPreparer.supportedMethods.contains(
                              draft.method,
                            )
                            ? draft.method
                            : 'GET',
                        decoration: const InputDecoration(labelText: 'Method'),
                        items: [
                          for (final method in RequestPreparer.supportedMethods)
                            DropdownMenuItem(
                              value: method,
                              child: Text(method),
                            ),
                        ],
                        onChanged: workspace.isSending
                            ? null
                            : (value) {
                                if (value != null) {
                                  _controller.updateDraft(
                                    (draft) => draft.copyWith(method: value),
                                  );
                                }
                              },
                      );
                      final url = TextFormField(
                        key: ValueKey('url-${workspace.draftRevision}'),
                        initialValue: draft.url,
                        enabled: !workspace.isSending,
                        keyboardType: TextInputType.url,
                        textInputAction: TextInputAction.go,
                        autocorrect: false,
                        enableSuggestions: false,
                        decoration: const InputDecoration(
                          labelText: 'Request URL',
                          hintText: 'https://api.example.com/v1/items',
                          prefixIcon: Icon(Icons.link),
                        ),
                        onChanged: (value) => _controller.updateDraft(
                          (draft) => draft.copyWith(url: value),
                        ),
                        onFieldSubmitted: (_) {
                          if (!workspace.isSending) _controller.send();
                        },
                      );
                      final send = FilledButton.icon(
                        onPressed: workspace.isSending
                            ? _controller.cancel
                            : _controller.send,
                        icon: workspace.isSending
                            ? const Icon(Icons.stop_circle_outlined)
                            : const Icon(Icons.send_rounded),
                        label: Text(workspace.isSending ? 'Cancel' : 'Send'),
                      );
                      if (compact) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            method,
                            const SizedBox(height: AppTheme.space2),
                            url,
                            const SizedBox(height: AppTheme.space2),
                            SizedBox(height: 52, child: send),
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(width: 180, child: method),
                          const SizedBox(width: AppTheme.space2),
                          Expanded(child: url),
                          const SizedBox(width: AppTheme.space2),
                          SizedBox(width: 112, child: send),
                        ],
                      );
                    },
                  ),
                  if (workspace.isSending) ...[
                    const SizedBox(height: AppTheme.space2),
                    const LinearProgressIndicator(
                      semanticsLabel: 'Sending request',
                    ),
                  ],
                  const SizedBox(height: AppTheme.space4),
                  DefaultTabController(
                    length: 4,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.space3),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TabBar(
                              onTap: (value) => setState(() => _tab = value),
                              tabs: const [
                                Tab(text: 'Params'),
                                Tab(text: 'Headers'),
                                Tab(text: 'Auth'),
                                Tab(text: 'Body'),
                              ],
                            ),
                            const SizedBox(height: AppTheme.space4),
                            IndexedStack(
                              index: _tab,
                              children: [
                                _KeyValueEditor(
                                  label: 'query parameter',
                                  items: draft.query,
                                  onAdd: _controller.addQueryItem,
                                  onUpdate: _controller.updateQueryItem,
                                  onRemove: _controller.removeQueryItem,
                                ),
                                _KeyValueEditor(
                                  label: 'header',
                                  items: draft.headers,
                                  onAdd: _controller.addHeader,
                                  onUpdate: _controller.updateHeader,
                                  onRemove: _controller.removeHeader,
                                ),
                                _AuthEditor(
                                  bearer: _bearer,
                                  username: _username,
                                  password: _password,
                                  onBearer: () {
                                    if (_bearer.text.trim().isEmpty) return;
                                    _controller.setAuthorization(
                                      AuthHeader.bearer(_bearer.text),
                                    );
                                    _bearer.clear();
                                    _showMessage(
                                      'Bearer header added and marked secret.',
                                    );
                                  },
                                  onBasic: () {
                                    _controller.setAuthorization(
                                      AuthHeader.basic(
                                        _username.text,
                                        _password.text,
                                      ),
                                    );
                                    _password.clear();
                                    _showMessage(
                                      'Basic header added and marked secret.',
                                    );
                                  },
                                ),
                                _BodyEditor(
                                  draft: draft,
                                  revision: workspace.draftRevision,
                                  onChanged: _controller.updateDraft,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.space4),
                  if (workspace.failure != null)
                    _FailurePanel(
                      failure: workspace.failure!,
                      onOpenSettings:
                          workspace.failure!.kind ==
                              HttpFailureKind.cleartextBlocked
                          ? widget.onOpenSettings
                          : null,
                    ),
                  if (workspace.response != null)
                    _ResponsePanel(response: workspace.response!),
                  if (workspace.response == null &&
                      workspace.failure == null &&
                      !workspace.isSending)
                    const _EmptyResponse(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _importCurl() async {
    final input = TextEditingController();
    final source = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import cURL'),
        content: SizedBox(
          width: 560,
          child: TextField(
            controller: input,
            minLines: 5,
            maxLines: 12,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: "curl -X POST -H 'Content-Type: application/json' …",
              helperText:
                  'Shell expansion and unsupported options are rejected.',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, input.text),
            child: const Text('Import'),
          ),
        ],
      ),
    );
    input.dispose();
    if (!mounted || source == null) return;
    try {
      _controller.replaceDraft(const CurlCodec().parse(source));
      _showMessage('cURL imported. Review secret fields before sending.');
    } on HttpFailure catch (failure) {
      _showMessage(failure.message);
    }
  }

  Future<void> _exportCurl() async {
    final command = const CurlCodec().export(widget.workspace.draft);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Redacted cURL'),
        content: SizedBox(
          width: 560,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Secret headers and recognized sensitive body fields are masked.',
              ),
              const SizedBox(height: AppTheme.space3),
              Container(
                padding: const EdgeInsets.all(AppTheme.space3),
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: SelectableText(command),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: command));
              if (context.mounted) Navigator.pop(context);
              _showMessage('Redacted cURL copied.');
            },
            icon: const Icon(Icons.copy),
            label: const Text('Copy'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _RequestToolbar extends StatelessWidget {
  const _RequestToolbar({
    required this.onNew,
    required this.onImport,
    required this.onExport,
  });

  final VoidCallback onNew;
  final VoidCallback onImport;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          'Request builder',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      IconButton(
        onPressed: onNew,
        tooltip: 'New request',
        icon: const Icon(Icons.add_circle_outline),
      ),
      IconButton(
        onPressed: onImport,
        tooltip: 'Import cURL',
        icon: const Icon(Icons.file_download_outlined),
      ),
      IconButton(
        onPressed: onExport,
        tooltip: 'Export redacted cURL',
        icon: const Icon(Icons.file_upload_outlined),
      ),
    ],
  );
}

class _KeyValueEditor extends StatelessWidget {
  const _KeyValueEditor({
    required this.label,
    required this.items,
    required this.onAdd,
    required this.onUpdate,
    required this.onRemove,
  });

  final String label;
  final List<KeyValueItem> items;
  final VoidCallback onAdd;
  final void Function(int index, KeyValueItem item) onUpdate;
  final void Function(int index) onRemove;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (items.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppTheme.space4),
          child: Text(
            'No ${label}s. Disabled rows are not sent.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      for (var index = 0; index < items.length; index++) ...[
        _KeyValueRow(
          label: label,
          item: items[index],
          onChanged: (item) => onUpdate(index, item),
          onRemove: () => onRemove(index),
        ),
        const SizedBox(height: AppTheme.space2),
      ],
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: Text('Add $label'),
        ),
      ),
    ],
  );
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow({
    required this.label,
    required this.item,
    required this.onChanged,
    required this.onRemove,
  });

  final String label;
  final KeyValueItem item;
  final ValueChanged<KeyValueItem> onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final fields = [
        TextFormField(
          key: ValueKey('${item.id}-key'),
          initialValue: item.key,
          enabled: item.enabled,
          decoration: InputDecoration(labelText: '$label name'),
          autocorrect: false,
          onChanged: (value) => onChanged(
            item.copyWith(
              key: value,
              isSecret: item.isSecret || SecretRedactor.isSensitiveName(value),
            ),
          ),
        ),
        TextFormField(
          key: ValueKey('${item.id}-value'),
          initialValue: item.value,
          enabled: item.enabled,
          obscureText: item.isSecret,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            labelText: 'Value',
            helperText: item.isSecret
                ? 'Masked and redacted from storage'
                : null,
          ),
          onChanged: (value) => onChanged(item.copyWith(value: value)),
        ),
      ];
      final controls = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Checkbox(
            value: item.enabled,
            onChanged: (value) =>
                onChanged(item.copyWith(enabled: value ?? true)),
            semanticLabel: 'Enable $label',
          ),
          IconButton(
            onPressed: () async {
              if (item.isSecret) {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Store as ordinary value?'),
                    content: const Text(
                      'This value may be written to local request history or saved requests without secure storage protection.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Keep secret'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Mark ordinary'),
                      ),
                    ],
                  ),
                );
                if (confirmed != true) return;
              }
              onChanged(item.copyWith(isSecret: !item.isSecret));
            },
            tooltip: item.isSecret ? 'Marked secret' : 'Mark secret',
            icon: Icon(item.isSecret ? Icons.lock : Icons.lock_open),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: 'Remove $label',
            icon: const Icon(Icons.remove_circle_outline),
          ),
        ],
      );
      if (constraints.maxWidth < 620) {
        return Column(
          children: [
            fields[0],
            const SizedBox(height: AppTheme.space2),
            fields[1],
            Align(alignment: Alignment.centerRight, child: controls),
          ],
        );
      }
      return Row(
        children: [
          Expanded(child: fields[0]),
          const SizedBox(width: AppTheme.space2),
          Expanded(child: fields[1]),
          controls,
        ],
      );
    },
  );
}

class _AuthEditor extends StatelessWidget {
  const _AuthEditor({
    required this.bearer,
    required this.username,
    required this.password,
    required this.onBearer,
    required this.onBasic,
  });

  final TextEditingController bearer;
  final TextEditingController username;
  final TextEditingController password;
  final VoidCallback onBearer;
  final VoidCallback onBasic;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Bearer token', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: AppTheme.space2),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              controller: bearer,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(labelText: 'Token'),
            ),
          ),
          const SizedBox(width: AppTheme.space2),
          FilledButton.tonal(onPressed: onBearer, child: const Text('Apply')),
        ],
      ),
      const SizedBox(height: AppTheme.space6),
      Text('Basic auth', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: AppTheme.space2),
      TextField(
        controller: username,
        autocorrect: false,
        decoration: const InputDecoration(labelText: 'Username'),
      ),
      const SizedBox(height: AppTheme.space2),
      TextField(
        controller: password,
        obscureText: true,
        autocorrect: false,
        enableSuggestions: false,
        decoration: const InputDecoration(labelText: 'Password'),
      ),
      const SizedBox(height: AppTheme.space2),
      Align(
        alignment: Alignment.centerLeft,
        child: FilledButton.tonal(
          onPressed: onBasic,
          child: const Text('Apply Basic header'),
        ),
      ),
      const SizedBox(height: AppTheme.space2),
      const Text(
        'Authorization is generated locally and sent only to the URL you choose.',
      ),
    ],
  );
}

class _BodyEditor extends StatelessWidget {
  const _BodyEditor({
    required this.draft,
    required this.revision,
    required this.onChanged,
  });

  final RequestDraft draft;
  final int revision;
  final void Function(RequestDraft Function(RequestDraft)) onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SegmentedButton<BodyMode>(
          segments: [
            for (final mode in BodyMode.values)
              ButtonSegment(value: mode, label: Text(mode.label)),
          ],
          selected: {draft.bodyMode},
          onSelectionChanged: (value) =>
              onChanged((draft) => draft.copyWith(bodyMode: value.single)),
        ),
      ),
      if (draft.bodyMode != BodyMode.none) ...[
        const SizedBox(height: AppTheme.space3),
        TextFormField(
          key: ValueKey('body-$revision'),
          initialValue: draft.body,
          minLines: 7,
          maxLines: 18,
          autocorrect: false,
          enableSuggestions: false,
          keyboardType: TextInputType.multiline,
          style: const TextStyle(fontFamily: 'monospace'),
          decoration: InputDecoration(
            labelText: '${draft.bodyMode.label} body',
            alignLabelWithHint: true,
            helperText: draft.bodyMode == BodyMode.form
                ? 'Use URL-encoded key=value&key2=value2 text.'
                : 'Environment variables use {{name}}.',
          ),
          onChanged: (value) =>
              onChanged((draft) => draft.copyWith(body: value)),
        ),
      ],
    ],
  );
}

class _FailurePanel extends StatelessWidget {
  const _FailurePanel({required this.failure, this.onOpenSettings});

  final HttpFailure failure;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppTheme.space4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error),
          const SizedBox(width: AppTheme.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _failureLabel(failure.kind),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppTheme.space1),
                Text(failure.message),
                if (failure.recovery != null) ...[
                  const SizedBox(height: AppTheme.space1),
                  Text(failure.recovery!),
                ],
                if (onOpenSettings != null) ...[
                  const SizedBox(height: AppTheme.space2),
                  TextButton(
                    onPressed: onOpenSettings,
                    child: const Text('Open settings'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );

  static String _failureLabel(HttpFailureKind kind) => switch (kind) {
    HttpFailureKind.invalidUrl => 'Invalid URL',
    HttpFailureKind.cleartextBlocked => 'Cleartext blocked',
    HttpFailureKind.dns => 'DNS lookup failed',
    HttpFailureKind.connectionRefused => 'Connection refused',
    HttpFailureKind.timeout => 'Request timed out',
    HttpFailureKind.tls => 'TLS verification failed',
    HttpFailureKind.redirect => 'Redirect failed',
    HttpFailureKind.cancelled => 'Request cancelled',
    HttpFailureKind.unsupportedEncoding => 'Unsupported encoding',
    HttpFailureKind.invalidRequest => 'Invalid request',
    HttpFailureKind.network => 'Network error',
    HttpFailureKind.unknown => 'Unexpected error',
  };
}

class _ResponsePanel extends StatefulWidget {
  const _ResponsePanel({required this.response});

  final ResponseSnapshot response;

  @override
  State<_ResponsePanel> createState() => _ResponsePanelState();
}

class _ResponsePanelState extends State<_ResponsePanel> {
  var _pretty = true;
  var _search = '';

  @override
  Widget build(BuildContext context) {
    final response = widget.response;
    final pretty = response.prettyJson();
    final content = _pretty && pretty != null ? pretty : response.body;
    final lines = const LineSplitter().convert(content);
    final visibleLines = _search.isEmpty
        ? lines
        : lines
              .where(
                (line) => line.toLowerCase().contains(_search.toLowerCase()),
              )
              .toList();
    final color = StatusColors.forCode(context, response.statusCode);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: AppTheme.space2,
              runSpacing: AppTheme.space2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Chip(
                  avatar: Icon(Icons.circle, size: 12, color: color),
                  label: Text(
                    '${response.statusCode} ${response.reasonPhrase}',
                  ),
                ),
                Chip(
                  avatar: const Icon(Icons.timer_outlined, size: 18),
                  label: Text('${response.elapsed.inMilliseconds} ms'),
                ),
                Chip(
                  avatar: const Icon(Icons.data_usage, size: 18),
                  label: Text(_formatBytes(response.receivedBytes)),
                ),
                if (response.contentType != null)
                  Chip(label: Text(response.contentType!)),
              ],
            ),
            if (response.truncated) ...[
              const SizedBox(height: AppTheme.space2),
              MaterialBanner(
                content: const Text(
                  'Response display stopped at the configured size limit.',
                ),
                leading: const Icon(Icons.content_cut),
                actions: const [SizedBox.shrink()],
              ),
            ],
            const SizedBox(height: AppTheme.space3),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text('Response headers (${response.headers.length})'),
              children: [
                for (final header in response.headers.entries)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(header.key),
                    subtitle: SelectableText(header.value.join('\n')),
                  ),
              ],
            ),
            const SizedBox(height: AppTheme.space2),
            Wrap(
              spacing: AppTheme.space2,
              runSpacing: AppTheme.space2,
              children: [
                if (pretty != null)
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Pretty')),
                      ButtonSegment(value: false, label: Text('Raw')),
                    ],
                    selected: {_pretty},
                    onSelectionChanged: (value) =>
                        setState(() => _pretty = value.single),
                  ),
                SizedBox(
                  width: 260,
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Search body',
                      prefixIcon: Icon(Icons.search),
                      isDense: true,
                    ),
                    onChanged: (value) => setState(() => _search = value),
                  ),
                ),
                IconButton(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: response.body));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Response copied. Review it before sharing; bodies can contain secrets.',
                        ),
                      ),
                    );
                  },
                  tooltip: 'Copy raw response',
                  icon: const Icon(Icons.copy),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.space2),
            Container(
              height: 360,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AppTheme.radius),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: visibleLines.isEmpty
                  ? const Center(child: Text('No matching lines'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(AppTheme.space3),
                      itemCount: visibleLines.length,
                      itemBuilder: (context, index) => SelectableText(
                        visibleLines[index],
                        style: const TextStyle(fontFamily: 'monospace'),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class _EmptyResponse extends StatelessWidget {
  const _EmptyResponse();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48),
    child: Column(
      children: [
        Icon(
          Icons.swap_vert_circle_outlined,
          size: 48,
          color: Theme.of(context).colorScheme.outline,
        ),
        const SizedBox(height: AppTheme.space3),
        Text('Send a request to inspect its response.'),
      ],
    ),
  );
}
