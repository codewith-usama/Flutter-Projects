import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/gemma_local_llm.dart';
import 'ai_providers.dart';

class AiScreen extends ConsumerWidget {
  const AiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncAi = ref.watch(aiControllerProvider);
    final controller = ref.read(aiControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.go('/'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('On-device AI'),
        centerTitle: true,
      ),
      body: asyncAi.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Something went wrong: $error')),
        data: (ai) => ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'An optional small language model that runs entirely on your '
              'phone. Nothing you play is sent anywhere.',
            ),
            const SizedBox(height: 16),
            const _Feature(
              icon: Icons.school_rounded,
              text:
                  'When you teach me something new, I work out the rest of '
                  'its facts so I can guess it next time.',
            ),
            const _Feature(
              icon: Icons.chat_bubble_rounded,
              text: 'I comment on my guesses and our games.',
            ),
            const SizedBox(height: 24),
            if (ai.downloading) ...[
              Text(
                'Downloading ${GemmaLocalLlm.modelName}… '
                '${((ai.progress ?? 0) * 100).toStringAsFixed(0)}%',
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: ai.progress),
            ] else if (!ai.installed)
              FilledButton.icon(
                onPressed: controller.download,
                icon: const Icon(Icons.download_rounded),
                label: Text(
                  'DOWNLOAD MODEL (${GemmaLocalLlm.approximateSize})',
                ),
              )
            else ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Use on-device AI'),
                subtitle: Text(GemmaLocalLlm.modelName),
                value: ai.enabled,
                onChanged: controller.setEnabled,
              ),
              TextButton.icon(
                onPressed: controller.remove,
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('DELETE MODEL'),
              ),
            ],
            if (ai.error != null) ...[
              const SizedBox(height: 16),
              Text(
                ai.error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            const Text(
              'The game works fully without the model: guessing always uses '
              'the built-in knowledge base.',
              style: TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
