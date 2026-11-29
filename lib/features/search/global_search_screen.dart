import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/data/data_repository.dart';
import '../library/urdu_reader_screen.dart';
import '../tools/arabic_roots_screen.dart';
import '../tools/hisab_kitab_screen.dart';
import '../tools/sarf_tool_screen.dart';
import '../tools/urdu_barqi_qaida_screen.dart';
import '../tools/zambeel_tool_screen.dart';

class GlobalSearchScreen extends ConsumerStatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  ConsumerState<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends ConsumerState<GlobalSearchScreen> {
  final TextEditingController _ctrl = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final books = ref.watch(booksProvider).value ?? [];
    final poems = ref.watch(poemsProvider).value ?? [];
    final roots = ref.watch(arabicRootsProvider).value ?? [];
    final quran = ref.watch(quranWordsProvider).value ?? [];

    final q = _q.trim();
    final matchedBooks = q.isEmpty
        ? const []
        : books
            .where((b) => b.title.contains(q) || b.description.contains(q))
            .take(15)
            .toList();
    final matchedPoems = q.isEmpty
        ? const []
        : poems
            .where((p) => p.name.contains(q) || p.poetry.contains(q))
            .take(15)
            .toList();
    final matchedRoots = q.isEmpty
        ? const []
        : roots
            .where((r) =>
                r.root.contains(q) ||
                r.masdar.contains(q) ||
                r.translation.contains(q) ||
                r.mustamalat.contains(q))
            .take(15)
            .toList();
    final matchedQuran = q.isEmpty
        ? const []
        : quran
            .where((w) => w.lafz.contains(q) || w.tarjuma.contains(q))
            .take(15)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          onChanged: (v) => setState(() => _q = v),
          decoration: InputDecoration(
            hintText: 'کتابیں، اشعار، عربی مادے یا قرآنی الفاظ تلاش کریں...',
            border: InputBorder.none,
            suffixIcon: _q.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _ctrl.clear();
                      setState(() => _q = '');
                    },
                  )
                : null,
          ),
        ),
      ),
      body: q.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('فوری ٹولز', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(Icons.account_tree_outlined),
                  title: const Text('علم الصرف ٹول'),
                  onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SarfToolScreen())),
                ),
                ListTile(
                  leading: const Icon(Icons.abc),
                  title: const Text('اردو برقی قاعدہ'),
                  onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const UrduBarqiQaidaScreen())),
                ),
                ListTile(
                  leading: const Icon(Icons.translate),
                  title: const Text('ایک ہزار عربی مادے'),
                  onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ArabicRootsScreen())),
                ),
                ListTile(
                  leading: const Icon(Icons.calculate),
                  title: const Text('حساب کتاب ٹول'),
                  onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const HisabKitabScreen())),
                ),
                ListTile(
                  leading: const Icon(Icons.edit_note),
                  title: const Text('زنبیل ٹول'),
                  onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ZambeelToolScreen())),
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (matchedRoots.isNotEmpty) ...[
                  Text('عربی مادے (${matchedRoots.length})', style: Theme.of(context).textTheme.titleMedium),
                  ...matchedRoots.map((r) => Card(
                        child: ListTile(
                          title: Text('${r.root} — ${r.translation}'),
                          subtitle: Text('مصدر: ${r.masdar} • ${r.mustamalat}'),
                        ),
                      )),
                  const SizedBox(height: 12),
                ],
                if (matchedPoems.isNotEmpty) ...[
                  Text('دیوانِ سَرسَری (${matchedPoems.length})', style: Theme.of(context).textTheme.titleMedium),
                  ...matchedPoems.map((p) => Card(
                        child: ListTile(
                          title: Text(p.name),
                          subtitle: Text(p.sinf),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => UrduReaderScreen(
                                id: 'poem_${p.slug}',
                                title: p.name,
                                subtitle: '${p.sinf} • ${p.bahr}',
                                content: p.cleanPoetry,
                              ),
                            ),
                          ),
                        ),
                      )),
                  const SizedBox(height: 12),
                ],
                if (matchedBooks.isNotEmpty) ...[
                  Text('تصانیفِ سَرسَری (${matchedBooks.length})', style: Theme.of(context).textTheme.titleMedium),
                  ...matchedBooks.map((b) => Card(
                        child: ListTile(
                          title: Text(b.title),
                          subtitle: Text(b.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                        ),
                      )),
                  const SizedBox(height: 12),
                ],
                if (matchedQuran.isNotEmpty) ...[
                  Text('لغت القرآن (${matchedQuran.length})', style: Theme.of(context).textTheme.titleMedium),
                  ...matchedQuran.map((w) => Card(
                        child: ListTile(
                          title: Text('${w.lafz} — ${w.tarjuma}'),
                          subtitle: Text('${w.sarf} • ${w.hawala}'),
                        ),
                      )),
                ],
                if (matchedRoots.isEmpty &&
                    matchedPoems.isEmpty &&
                    matchedBooks.isEmpty &&
                    matchedQuran.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text('کوئی نتیجہ نہیں ملا۔'),
                    ),
                  ),
              ],
            ),
    );
  }
}
