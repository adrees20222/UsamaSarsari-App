import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';

class UrduReaderScreen extends ConsumerWidget {
  const UrduReaderScreen({
    super.key,
    required this.id,
    required this.title,
    required this.subtitle,
    required this.content,
    this.metadata = const [],
  });

  final String id;
  final String title;
  final String subtitle;
  final String content;
  final List<String> metadata;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final isBookmarked = settings.bookmarkedIds.contains(id);

    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: isBookmarked ? 'بک مارک ہٹائیں' : 'بک مارک کریں',
            icon: Icon(isBookmarked ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () => notifier.toggleBookmark(id),
          ),
          IconButton(
            tooltip: 'شیئر کریں',
            icon: const Icon(Icons.share),
            onPressed: () {
              SharePlus.instance.share(
                ShareParams(text: '$title\n$subtitle\n\n$content'),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              top: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
            ),
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: 'فونٹ چھوٹا کریں',
                icon: const Icon(Icons.text_decrease),
                onPressed: () => notifier.setFontScale(settings.fontScale - 0.1),
              ),
              Expanded(
                child: Slider(
                  value: settings.fontScale,
                  min: 0.85,
                  max: 1.5,
                  divisions: 13,
                  onChanged: notifier.setFontScale,
                ),
              ),
              IconButton(
                tooltip: 'فونٹ بڑا کریں',
                icon: const Icon(Icons.text_increase),
                onPressed: () => notifier.setFontScale(settings.fontScale + 0.1),
              ),
              PopupMenuButton<AppThemeMode>(
                tooltip: 'تھیم تبدیل کریں',
                icon: const Icon(Icons.palette_outlined),
                onSelected: notifier.setThemeMode,
                itemBuilder: (_) => const [
                  PopupMenuItem(value: AppThemeMode.light, child: Text('روشن (Light)')),
                  PopupMenuItem(value: AppThemeMode.sepia, child: Text('سیپیا (Sepia)')),
                  PopupMenuItem(value: AppThemeMode.dark, child: Text('ڈارک (Dark)')),
                ],
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.primary),
            ),
          ],
          if (metadata.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: metadata
                  .where((m) => m.trim().isNotEmpty)
                  .map((m) => Chip(label: Text(m)))
                  .toList(),
            ),
          ],
          const Divider(height: 28),
          SelectableText(
            content,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: 19 * settings.fontScale,
                  height: 2.05,
                ),
          ),
        ],
      ),
    );
  }
}
