import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/data/data_repository.dart';
import '../../core/models/portal_models.dart';
import '../../core/widgets/in_app_web_screen.dart';
import '../tools/arabic_roots_screen.dart';
import '../tools/hisab_kitab_screen.dart';
import '../tools/sarf_tool_screen.dart';
import '../tools/urdu_barqi_qaida_screen.dart';
import '../tools/zambeel_tool_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({
    super.key,
    required this.onOpenSearch,
    required this.onSwitchTab,
  });

  final VoidCallback onOpenSearch;
  final ValueChanged<int> onSwitchTab;

  void _openItem(BuildContext context, ProjectItem item) {
    final link = item.link.toLowerCase();
    if (link.contains('sarf-tool')) {
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SarfToolScreen()));
      return;
    }
    if (link.contains('urdu-barqi-qaida')) {
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const UrduBarqiQaidaScreen()));
      return;
    }
    if (link.contains('1000-arabic-root-words')) {
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ArabicRootsScreen()));
      return;
    }
    if (link.contains('hisab-kitab')) {
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const HisabKitabScreen()));
      return;
    }
    if (link.contains('zambeel') && !link.contains('offers')) {
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ZambeelToolScreen()));
      return;
    }
    if (link.contains('/books') || link.contains('diwan-e-sarsari')) {
      onSwitchTab(2);
      return;
    }

    final targetUrl = link.startsWith('http')
        ? item.link
        : 'https://usamasarsari.com${item.link}';
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => InAppWebScreen(title: item.title, url: targetUrl),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quranAsync = ref.watch(quranWordsProvider);
    final chaarAsync = ref.watch(chaarLughatProvider);
    final projectsAsync = ref.watch(projectsProvider);
    final guideAsync = ref.watch(guideProvider);

    final dayIndex = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;

    return Scaffold(
      appBar: AppBar(
        title: const Text('محمد اسامہ سَرسَری'),
        actions: [
          IconButton(
            tooltip: 'تلاش کریں',
            icon: const Icon(Icons.search),
            onPressed: onOpenSearch,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(projectsProvider);
          ref.invalidate(quranWordsProvider);
          ref.invalidate(chaarLughatProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Word of the Day Card
            Card(
              color: const Color(0xFF0F766E),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.auto_awesome, color: Colors.amberAccent),
                        SizedBox(width: 8),
                        Text(
                          'آج کے منتخب الفاظ',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    quranAsync.when(
                      loading: () => const Text('لوڈ ہو رہا ہے...', style: TextStyle(color: Colors.white70)),
                      error: (_, _) => const SizedBox.shrink(),
                      data: (words) {
                        if (words.isEmpty) return const SizedBox.shrink();
                        final w = words[dayIndex % words.length];
                        return InkWell(
                          onTap: () => _showQuranWordDialog(context, w),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'آج کا قرآنی لفظ: ${w.lafz}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'ترجمہ: ${w.tarjuma} • ${w.hawala}',
                                  style: const TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    chaarAsync.when(
                      loading: () => const SizedBox.shrink(),
                      error: (_, _) => const SizedBox.shrink(),
                      data: (items) {
                        if (items.isEmpty) return const SizedBox.shrink();
                        final c = items[dayIndex % items.length];
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${c.image} آج کا لفظ: ${c.urdu}  |  عربی: ${c.arabic}  |  English: ${c.english}',
                            style: const TextStyle(color: Colors.white, fontSize: 15),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Quick-Launch Tools Strip
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('فوری ٹولز', style: Theme.of(context).textTheme.titleLarge),
                TextButton(
                  onPressed: () => onSwitchTab(0),
                  child: const Text('تمام ٹولز'),
                ),
              ],
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _quickToolChip(context, 'علم الصرف ٹول', Icons.account_tree_outlined, const SarfToolScreen()),
                  _quickToolChip(context, 'اردو برقی قاعدہ', Icons.abc, const UrduBarqiQaidaScreen()),
                  _quickToolChip(context, 'ایک ہزار عربی مادے', Icons.translate, const ArabicRootsScreen()),
                  _quickToolChip(context, 'حساب کتاب ٹول', Icons.calculate, const HisabKitabScreen()),
                  _quickToolChip(context, 'زنبیل ٹول', Icons.edit_note, const ZambeelToolScreen()),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Guided Learning Wizard
            guideAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (guide) => _GuideWizardCard(guide: guide),
            ),
            const SizedBox(height: 16),

            // Dynamic Portal Sections
            projectsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('سیکشنز لوڈ نہیں ہو سکے: $e'),
              data: (sections) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: sections.map((section) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          section.title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      ...section.items.map(
                        (item) => Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text(item.icon, style: const TextStyle(fontSize: 20)),
                            ),
                            title: Text(item.title),
                            subtitle: Text(
                              item.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _openItem(context, item),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickToolChip(
    BuildContext context,
    String title,
    IconData icon,
    Widget screen,
  ) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: ActionChip(
        avatar: Icon(icon, size: 18),
        label: Text(title),
        onPressed: () {
          Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
        },
      ),
    );
  }

  void _showQuranWordDialog(BuildContext context, QuranWordEntry w) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(w.lafz),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('مادہ / جذر: ${w.jazar}'),
              Text('صرف: ${w.sarf}'),
              Text('نحو: ${w.nahw}'),
              Text('ترجمہ: ${w.tarjuma}'),
              Text('حوالہ: ${w.hawala}'),
              if (w.more.isNotEmpty) ...[
                const Divider(),
                Text(w.more),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('بند کریں'),
          ),
        ],
      ),
    );
  }
}

class _GuideWizardCard extends StatefulWidget {
  const _GuideWizardCard({required this.guide});
  final Map<String, dynamic> guide;

  @override
  State<_GuideWizardCard> createState() => _GuideWizardCardState();
}

class _GuideWizardCardState extends State<_GuideWizardCard> {
  String _nodeKey = 'start';

  @override
  Widget build(BuildContext context) {
    final node = widget.guide[_nodeKey] as Map<String, dynamic>?;
    if (node == null) return const SizedBox.shrink();

    final question = (node['question'] ?? '').toString();
    final options = (node['options'] as List<dynamic>? ?? []);
    final resultSections = (node['result_sections'] as List<dynamic>? ?? []);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'رہنمائی وزٹ',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (_nodeKey != 'start')
                  TextButton(
                    onPressed: () => setState(() => _nodeKey = 'start'),
                    child: const Text('دوبارہ شروع کریں'),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(question, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: options.map((opt) {
                final map = Map<String, dynamic>.from(opt as Map);
                final text = (map['text'] ?? '').toString();
                final next = map['next']?.toString();
                final wa = map['result_whatsapp']?.toString();
                return ActionChip(
                  label: Text(text),
                  onPressed: () {
                    if (next != null && widget.guide.containsKey(next)) {
                      setState(() => _nodeKey = next);
                    } else if (wa != null) {
                      launchUrl(
                        Uri.parse('https://wa.me/92${wa.substring(1)}'),
                        mode: LaunchMode.externalApplication,
                      );
                    }
                  },
                );
              }).toList(),
            ),
            if (resultSections.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'موزوں سیکشنز: ${resultSections.join(' • ')}',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Theme.of(context).colorScheme.primary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
