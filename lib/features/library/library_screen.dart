import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/data/data_repository.dart';
import '../../core/models/portal_models.dart';
import '../../core/widgets/in_app_web_screen.dart';
import 'urdu_reader_screen.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key, required this.onOpenSearch});
  final VoidCallback onOpenSearch;

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String _bookTag = 'سب';
  String _poemSinf = 'سب';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('کتب، دیوان اور لغات'),
        actions: [
          IconButton(
            tooltip: 'تلاش کریں',
            icon: const Icon(Icons.search),
            onPressed: widget.onOpenSearch,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'تصانیفِ سَرسَری'),
            Tab(text: 'دیوانِ سَرسَری'),
            Tab(text: 'لغت القرآن'),
            Tab(text: 'چار لغات'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildBooksTab(),
          _buildPoemsTab(),
          _buildQuranDictTab(),
          _buildChaarLughatTab(),
        ],
      ),
    );
  }

  Widget _buildBooksTab() {
    final booksAsync = ref.watch(booksProvider);
    return booksAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('خرابی: $e')),
      data: (books) {
        final tags = <String>{'سب'};
        for (final b in books) {
          tags.addAll(b.tags);
        }
        final filtered = _bookTag == 'سب'
            ? books
            : books.where((b) => b.tags.contains(_bookTag)).toList();

        return Column(
          children: [
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                children: tags.map((tag) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ChoiceChip(
                      label: Text(tag),
                      selected: _bookTag == tag,
                      onSelected: (_) => setState(() => _bookTag = tag),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final b = filtered[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      title: Text(b.title),
                      subtitle: Text(
                        b.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Chip(
                        label: Text(b.isFree ? 'مفت' : b.price),
                      ),
                      onTap: () => _showBookDetail(b),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  void _showBookDetail(BookEntry b) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(b.title, style: Theme.of(context).textTheme.headlineSmall),
            if (b.author.isNotEmpty) Text('مصنف: ${b.author}'),
            const SizedBox(height: 10),
            Text(b.description),
            const SizedBox(height: 12),
            if (b.tags.isNotEmpty)
              Wrap(
                spacing: 6,
                children: b.tags.map((t) => Chip(label: Text(t))).toList(),
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  final url = b.link.startsWith('http')
                      ? b.link
                      : 'https://usamasarsari.com${b.link}';
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => InAppWebScreen(title: b.title, url: url),
                    ),
                  );
                },
                icon: const Icon(Icons.menu_book),
                label: Text(b.isFree ? 'کتاب کھولیں' : 'تفصیل / حاصل کریں (${b.price})'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPoemsTab() {
    final poemsAsync = ref.watch(poemsProvider);
    return poemsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('خرابی: $e')),
      data: (poems) {
        final sinfs = <String>{'سب'};
        for (final p in poems) {
          if (p.sinf.isNotEmpty) sinfs.add(p.sinf);
        }
        final filtered = _poemSinf == 'سب'
            ? poems
            : poems.where((p) => p.sinf == _poemSinf).toList();

        return Column(
          children: [
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                children: sinfs.map((s) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ChoiceChip(
                      label: Text(s),
                      selected: _poemSinf == s,
                      onSelected: (_) => setState(() => _poemSinf = s),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final p = filtered[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      title: Text(p.name),
                      subtitle: Text('${p.sinf} • ${p.bahr}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => UrduReaderScreen(
                              id: 'poem_${p.slug}',
                              title: p.name,
                              subtitle: '${p.sinf} • ${p.bahr}',
                              content: p.cleanPoetry,
                              metadata: [p.wazn, ...p.topics],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuranDictTab() {
    final quranAsync = ref.watch(quranWordsProvider);
    return quranAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('خرابی: $e')),
      data: (words) => ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: words.length,
        itemBuilder: (context, index) {
          final w = words[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text('${w.lafz} — ${w.tarjuma}'),
              subtitle: Text('مادہ: ${w.jazar} • ${w.sarf} • ${w.hawala}'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => UrduReaderScreen(
                      id: 'quran_${w.lafz}_$index',
                      title: w.lafz,
                      subtitle: w.tarjuma,
                      content:
                          'مادہ: ${w.jazar}\nصرف: ${w.sarf}\nنحو: ${w.nahw}\nحوالہ: ${w.hawala}\n\n${w.more}',
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildChaarLughatTab() {
    final chaarAsync = ref.watch(chaarLughatProvider);
    return chaarAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('خرابی: $e')),
      data: (entries) => ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: entries.length,
        itemBuilder: (context, index) {
          final e = entries[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Text(e.image, style: const TextStyle(fontSize: 26)),
              title: Text('${e.urdu} (${e.arabic})'),
              subtitle: Text('فارسی: ${e.persian} • English: ${e.english}'),
              trailing: Text(e.category, style: const TextStyle(fontSize: 12)),
            ),
          );
        },
      ),
    );
  }
}
