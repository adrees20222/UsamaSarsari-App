import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/data/data_repository.dart';
import '../../core/models/portal_models.dart';

class ArabicRootsScreen extends ConsumerStatefulWidget {
  const ArabicRootsScreen({super.key});

  @override
  ConsumerState<ArabicRootsScreen> createState() => _ArabicRootsScreenState();
}

class _ArabicRootsScreenState extends ConsumerState<ArabicRootsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  bool _flashcardMode = false;
  int _flashIndex = 0;
  bool _showAnswer = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ArabicRootEntry> _filter(List<ArabicRootEntry> all) {
    final q = _query.trim();
    if (q.isEmpty) return all;
    return all.where((e) {
      return e.root.contains(q) ||
          e.masdar.contains(q) ||
          e.translation.contains(q) ||
          e.mustamalat.contains(q);
    }).toList();
  }

  void _copyEntry(ArabicRootEntry entry) {
    final text =
        'مادہ: ${entry.root}\nمصدر: ${entry.masdar}\nترجمہ: ${entry.translation}\nاردو الفاظ: ${entry.mustamalat}';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('مادہ کاپی ہو گیا'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  Future<void> _openAlmaany(String root) async {
    final clean = root.replaceAll(' ', '');
    final uri = Uri.parse('https://www.almaany.com/ar/dict/ar-ar/$clean/');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final rootsAsync = ref.watch(arabicRootsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ایک ہزار عربی مادے'),
        actions: [
          IconButton(
            tooltip: _flashcardMode ? 'فہرست موڈ' : 'فلیش کارڈ موڈ',
            icon: Icon(_flashcardMode ? Icons.list_alt : Icons.style),
            onPressed: () {
              setState(() {
                _flashcardMode = !_flashcardMode;
                _showAnswer = false;
              });
            },
          ),
        ],
      ),
      body: rootsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('ڈیٹا لوڈ نہیں ہو سکا: $e')),
        data: (allRoots) {
          final filtered = _filter(allRoots);

          if (_flashcardMode && filtered.isNotEmpty) {
            final safeIndex = _flashIndex % filtered.length;
            final item = filtered[safeIndex];
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'کارڈ ${safeIndex + 1} از ${filtered.length}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => setState(() => _showAnswer = !_showAnswer),
                    child: Card(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          children: [
                            Text(
                              item.root,
                              style: const TextStyle(
                                fontFamily: 'AlQalam',
                                fontSize: 42,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'مصدر: ${item.masdar}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 20),
                            if (_showAnswer) ...[
                              const Divider(),
                              const SizedBox(height: 12),
                              Text(
                                'ترجمہ: ${item.translation}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'اردو میں مستعمل الفاظ:\n${item.mustamalat}',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ] else
                              Text(
                                'معنی دیکھنے کے لیے کارڈ پر ٹیپ کریں',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () {
                          setState(() {
                            _flashIndex =
                                (safeIndex - 1 + filtered.length) %
                                    filtered.length;
                            _showAnswer = false;
                          });
                        },
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('پچھلا'),
                      ),
                      FilledButton.icon(
                        onPressed: () {
                          setState(() {
                            _flashIndex = (safeIndex + 1) % filtered.length;
                            _showAnswer = false;
                          });
                        },
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('اگلا'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'مادہ، مصدر، ترجمہ یا اردو لفظ تلاش کریں...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'کل مادے: ${filtered.length}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      'فلیش کارڈ کے لیے اوپر آئیکن دبائیں',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    item.root,
                                    style: TextStyle(
                                      fontFamily: 'AlQalam',
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'مصدر: ${item.masdar}',
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'کاپی',
                                  icon: const Icon(Icons.copy, size: 20),
                                  onPressed: () => _copyEntry(item),
                                ),
                                IconButton(
                                  tooltip: 'المعانی ڈکشنری',
                                  icon: const Icon(Icons.open_in_new, size: 20),
                                  onPressed: () => _openAlmaany(item.root),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'ترجمہ: ${item.translation}',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            if (item.mustamalat.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'اردو الفاظ: ${item.mustamalat}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
