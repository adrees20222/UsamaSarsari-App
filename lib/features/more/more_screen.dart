import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/data/data_repository.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/update/app_update_service.dart';
import '../../core/widgets/in_app_web_screen.dart';
import 'about_screen.dart';
import 'donate_screen.dart';
import 'policies_screen.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final likesAsync = ref.watch(likeCountProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('مزید اور ترتیبات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ظاہری شکل و فونٹ', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  SegmentedButton<AppThemeMode>(
                    segments: const [
                      ButtonSegment(value: AppThemeMode.light, label: Text('روشن')),
                      ButtonSegment(value: AppThemeMode.sepia, label: Text('سیپیا')),
                      ButtonSegment(value: AppThemeMode.dark, label: Text('ڈارک')),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (v) => notifier.setThemeMode(v.first),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<UrduFontFamily>(
                    initialValue: settings.fontFamily,
                    decoration: const InputDecoration(
                      labelText: 'اردو فونٹ منتخب کریں',
                      border: OutlineInputBorder(),
                    ),
                    items: UrduFontFamily.values
                        .map((f) => DropdownMenuItem(value: f, child: Text(f.displayName)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) notifier.setFontFamily(v);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('فونٹ سائز:'),
                      Expanded(
                        child: Slider(
                          value: settings.fontScale,
                          min: 0.85,
                          max: 1.5,
                          divisions: 13,
                          onChanged: notifier.setFontScale,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(
                settings.hasLikedSite ? Icons.thumb_up : Icons.thumb_up_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: const Text('ویب سائٹ / ایپ پسند کریں'),
              subtitle: likesAsync.when(
                loading: () => const Text('لوڈ ہو رہا ہے...'),
                error: (_, _) => const Text('3,741+ پسندیدگیاں'),
                data: (count) => Text(
                  'کل پسندیدگیاں: ${settings.hasLikedSite ? count + 1 : count}',
                ),
              ),
              trailing: FilledButton.tonal(
                onPressed: settings.hasLikedSite ? null : notifier.markLiked,
                child: Text(settings.hasLikedSite ? 'پسند کیا گیا' : 'پسند 👍'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.bookmark_outline),
                  title: const Text('محفوظ شدہ بک مارکس'),
                  trailing: Text('${settings.bookmarkedIds.length}'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('تعارف (محمد اسامہ سَرسَری)'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.question_answer_outlined),
                  title: const Text('استقبالیہ / سوال جواب'),
                  onTap: () => _openInApp(
                    context,
                    'استقبالیہ / سوال جواب',
                    'https://usamasarsari.com/istiqbalia/',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.volunteer_activism_outlined),
                  title: const Text('تعاون (Donate)'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => const DonateScreen()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('پرائیویسی پالیسی اور شرائط'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => const PoliciesScreen()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.system_update_outlined),
                  title: const Text('ایپ اپڈیٹ چیک کریں'),
                  onTap: () => AppUpdateService()
                      .checkAndPrompt(context, silentIfUpToDate: false),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.share_outlined),
                  title: const Text('ایپ شیئر کریں'),
                  onTap: () {
                    SharePlus.instance.share(
                      ShareParams(
                        text: 'محمد اسامہ سَرسَری کے اردو و عربی تعلیمی ٹولز اور کتب: https://usamasarsari.com/',
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('جملہ حقوق کی عام اجازت', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  const Text(
                    'اس ویب سائٹ اور ایپ پر موجود تحریرات و علمی مواد کو بغیر کسی تبدیلی کے، مصنف کے نام اور حوالے کے ساتھ شائع کرنے کی عام اجازت ہے۔',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openInApp(BuildContext context, String title, String url) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => InAppWebScreen(title: title, url: url),
      ),
    );
  }
}
