import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencies.dart';
import '../../engines/image/image_engine.dart';
import '../../file_core/domain/file_models.dart';
import '../operations/run_operation.dart';
import '../settings/settings_controller.dart';

final class ImageOperationScreen extends ConsumerStatefulWidget {
  const ImageOperationScreen({
    required this.inputs,
    required this.kind,
    super.key,
  });

  final List<FileDescriptor> inputs;
  final OperationKind kind;

  @override
  ConsumerState<ImageOperationScreen> createState() =>
      _ImageOperationScreenState();
}

final class _ImageOperationScreenState
    extends ConsumerState<ImageOperationScreen> {
  late ImageOutputFormat _format;
  final _width = TextEditingController();
  final _height = TextEditingController();
  int _quality = 85;
  int _rotation = 90;
  int? _scalePercent;
  bool _lockAspect = true;
  bool _doNotUpscale = true;
  bool _webpLossless = false;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsControllerProvider).value;
    _format = ImageOutputFormat.values.firstWhere(
      (value) => value.name == settings?.defaultImageFormat,
      orElse: () => switch (widget.inputs.first.format.kind) {
        DetectedFileKind.png => ImageOutputFormat.png,
        DetectedFileKind.webp => ImageOutputFormat.webp,
        _ => ImageOutputFormat.jpeg,
      },
    );
    _quality = settings?.defaultImageQuality ?? 85;
  }

  @override
  void dispose() {
    _width.dispose();
    _height.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final conversion = widget.kind == OperationKind.convertImage;
    final resize = widget.kind == OperationKind.resizeImage;
    final rotate = widget.kind == OperationKind.rotateImage;
    final compression = widget.kind == OperationKind.compressImage;
    final losesAlpha =
        _format == ImageOutputFormat.jpeg &&
        widget.inputs.any(
          (file) =>
              file.format.kind == DetectedFileKind.png ||
              file.format.kind == DetectedFileKind.webp,
        );
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${widget.inputs.length} image${widget.inputs.length == 1 ? '' : 's'} selected',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<ImageOutputFormat>(
            initialValue: _format,
            decoration: const InputDecoration(labelText: 'Output format'),
            items: [
              for (final value in ImageOutputFormat.values)
                DropdownMenuItem(
                  value: value,
                  child: Text(value.name.toUpperCase()),
                ),
            ],
            onChanged: (value) => setState(() => _format = value ?? _format),
          ),
          if (resize) ...[
            const SizedBox(height: 16),
            DropdownButtonFormField<int?>(
              initialValue: _scalePercent,
              decoration: const InputDecoration(labelText: 'Resize preset'),
              items: const [
                DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Custom dimensions'),
                ),
                DropdownMenuItem<int?>(value: 25, child: Text('25%')),
                DropdownMenuItem<int?>(value: 50, child: Text('50%')),
                DropdownMenuItem<int?>(value: 75, child: Text('75%')),
                DropdownMenuItem<int?>(value: 100, child: Text('100%')),
              ],
              onChanged: (value) {
                setState(() {
                  _scalePercent = value;
                  if (value != null) {
                    _width.clear();
                    _height.clear();
                  }
                });
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _width,
                    enabled: _scalePercent == null,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Width (px)'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _height,
                    enabled: _scalePercent == null,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Height (px)'),
                  ),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Lock aspect ratio'),
              value: _lockAspect,
              onChanged: (value) => setState(() => _lockAspect = value),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Do not upscale'),
              value: _doNotUpscale,
              onChanged: (value) => setState(() => _doNotUpscale = value),
            ),
          ],
          if (rotate) ...[
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              initialValue: _rotation,
              decoration: const InputDecoration(labelText: 'Rotate clockwise'),
              items: const [
                DropdownMenuItem(value: 90, child: Text('90°')),
                DropdownMenuItem(value: 180, child: Text('180°')),
                DropdownMenuItem(value: 270, child: Text('270°')),
              ],
              onChanged: (value) => setState(() => _rotation = value ?? 90),
            ),
          ],
          if (_format == ImageOutputFormat.jpeg ||
              _format == ImageOutputFormat.webp) ...[
            const SizedBox(height: 16),
            Text('Quality: $_quality'),
            Slider(
              value: _quality.toDouble(),
              min: 25,
              max: 100,
              divisions: 15,
              label: '$_quality',
              onChanged: (value) => setState(() => _quality = value.round()),
            ),
          ],
          if (_format == ImageOutputFormat.webp)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Lossless WebP'),
              subtitle: const Text(
                'Quality is used only when lossless is off.',
              ),
              value: _webpLossless,
              onChanged: (value) => setState(() => _webpLossless = value),
            ),
          if (losesAlpha)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'JPEG does not support transparency. Transparent pixels will be placed on a white background.',
                ),
              ),
            ),
          if (conversion || compression) const SizedBox(height: 8),
          const Text(
            'The original file is never modified. Output is created as a new managed result.',
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _running ? null : _run,
            icon: _running
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.play_arrow),
            label: Text(_running ? 'Working…' : 'Start'),
          ),
        ],
      ),
    );
  }

  String get _title => switch (widget.kind) {
    OperationKind.resizeImage => 'Resize image',
    OperationKind.compressImage => 'Compress image',
    OperationKind.rotateImage => 'Rotate image',
    _ => 'Convert image',
  };

  Future<void> _run() async {
    setState(() => _running = true);
    final config = ImageTransformConfig(
      outputFormat: _format,
      width: int.tryParse(_width.text.trim()),
      height: int.tryParse(_height.text.trim()),
      scalePercent: _scalePercent,
      lockAspectRatio: _lockAspect,
      doNotUpscale: _doNotUpscale,
      rotationDegrees: widget.kind == OperationKind.rotateImage ? _rotation : 0,
      quality: _quality,
      webpLossless: _webpLossless,
    );
    await runTrackedOperation(
      context: context,
      ref: ref,
      kind: widget.kind,
      start: (onProgress) => ref
          .read(processingCoordinatorProvider)
          .transformImages(
            inputs: widget.inputs,
            config: config,
            kind: widget.kind,
            onProgress: onProgress,
          ),
    );
    if (mounted) setState(() => _running = false);
  }
}
