import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/data/data_repository.dart';

class _LetterFamily {
  const _LetterFamily(this.title, this.color, this.letters);
  final String title;
  final Color color;
  final List<String> letters;
}

const List<_LetterFamily> _urduFamilies = [
  _LetterFamily('الف', Color(0xFF0D9488), ['آ', 'ا']),
  _LetterFamily('ب خاندان', Color(0xFF2563EB), ['ب', 'بھ', 'پ', 'پھ', 'ت', 'تھ', 'ٹ', 'ٹھ', 'ث']),
  _LetterFamily('ج خاندان', Color(0xFF7C3AED), ['ج', 'جھ', 'چ', 'چھ', 'ح', 'خ']),
  _LetterFamily('د خاندان', Color(0xFFDB2777), ['د', 'دھ', 'ڈ', 'ڈھ', 'ذ']),
  _LetterFamily('ر خاندان', Color(0xFFEA580C), ['ر', 'رھ', 'ڑ', 'ڑھ', 'ز', 'ژ']),
  _LetterFamily('س ش', Color(0xFF059669), ['س', 'ش']),
  _LetterFamily('ص ض', Color(0xFF0284C7), ['ص', 'ض']),
  _LetterFamily('ط ظ', Color(0xFF9333EA), ['ط', 'ظ']),
  _LetterFamily('ع غ', Color(0xFFD97706), ['ع', 'غ']),
  _LetterFamily('دیگر حروف', Color(0xFF4F46E5), ['ف', 'ق', 'ک', 'کھ', 'گ', 'گھ', 'ل', 'م', 'ن', 'ں', 'و', 'ہ', 'ھ', 'ء', 'ی', 'ے']),
];

enum _LetterPos { all, start, middle, end }

class UrduBarqiQaidaScreen extends ConsumerStatefulWidget {
  const UrduBarqiQaidaScreen({super.key});

  @override
  ConsumerState<UrduBarqiQaidaScreen> createState() =>
      _UrduBarqiQaidaScreenState();
}

class _UrduBarqiQaidaScreenState extends ConsumerState<UrduBarqiQaidaScreen> {
  final AudioPlayer _player = AudioPlayer();
  String? _selectedWord;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _playClick() async {
    HapticFeedback.lightImpact();
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/click.mp3'));
    } catch (_) {}
  }

  String _stripEmoji(String entry) {
    final idx = entry.indexOf(' ');
    return idx == -1 ? entry : entry.substring(idx + 1).trim();
  }

  List<String> _filterWords(
    List<String> allWords,
    String letter,
    _LetterPos pos,
  ) {
    return allWords.where((entry) {
      final word = _stripEmoji(entry);
      if (!word.contains(letter)) return false;
      switch (pos) {
        case _LetterPos.all:
          return true;
        case _LetterPos.start:
          return word.startsWith(letter);
        case _LetterPos.end:
          return word.endsWith(letter);
        case _LetterPos.middle:
          final first = word.indexOf(letter);
          return first > 0 && !word.endsWith(letter);
      }
    }).toList();
  }

  void _openLetterSheet(String letter, Color accent, List<String> allWords) {
    _playClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        _LetterPos pos = _LetterPos.all;
        return StatefulBuilder(
          builder: (context, setModalState) {
            final matches = _filterWords(allWords, letter, pos);
            return DraggableScrollableSheet(
              initialChildSize: 0.78,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              expand: false,
              builder: (context, scrollController) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                    children: [
                      Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: accent,
                            child: Text(
                              letter,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'حرف "$letter" کے الفاظ',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                Text(
                                  '${matches.length} الفاظ دستیاب ہیں',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _posChip('سب', _LetterPos.all, pos, (v) {
                              _playClick();
                              setModalState(() => pos = v);
                            }),
                            const SizedBox(width: 8),
                            _posChip('شروع میں', _LetterPos.start, pos, (v) {
                              _playClick();
                              setModalState(() => pos = v);
                            }),
                            const SizedBox(width: 8),
                            _posChip('درمیان میں', _LetterPos.middle, pos, (v) {
                              _playClick();
                              setModalState(() => pos = v);
                            }),
                            const SizedBox(width: 8),
                            _posChip('آخر میں', _LetterPos.end, pos, (v) {
                              _playClick();
                              setModalState(() => pos = v);
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: matches.isEmpty
                            ? Center(
                                child: Text(
                                  'اس مقام پر کوئی لفظ نہیں ملا۔',
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              )
                            : GridView.builder(
                                controller: scrollController,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 2.3,
                                  mainAxisSpacing: 10,
                                  crossAxisSpacing: 10,
                                ),
                                itemCount: matches.length,
                                itemBuilder: (context, index) {
                                  final item = matches[index];
                                  final isSelected = _selectedWord == item;
                                  return InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: () {
                                      _playClick();
                                      setModalState(() => _selectedWord = item);
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 180),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? const Color(0xFFFEF08A)
                                            : Theme.of(context)
                                                .colorScheme
                                                .surfaceContainerHighest
                                                .withValues(alpha: 0.45),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: isSelected
                                              ? const Color(0xFFEAB308)
                                              : accent.withValues(alpha: 0.25),
                                          width: isSelected ? 2 : 1,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          item,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                            color: isSelected
                                                ? Colors.black87
                                                : null,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _posChip(
    String label,
    _LetterPos value,
    _LetterPos current,
    ValueChanged<_LetterPos> onSelected,
  ) {
    return ChoiceChip(
      label: Text(label),
      selected: value == current,
      onSelected: (_) => onSelected(value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wordsAsync = ref.watch(qaidaWordsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('اردو برقی قاعدہ'),
      ),
      body: wordsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('ڈیٹا لوڈ نہیں ہو سکا: $e')),
        data: (allWords) {
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _urduFamilies.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 24,
                          backgroundColor: Color(0xFF0D9488),
                          child: Icon(Icons.menu_book, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'حروفِ تہجی اور مرکب حروف',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                'کسی بھی حرف پر ٹیپ کریں اور شروع، درمیان یا آخر کے ${allWords.length} الفاظ سیکھیں۔',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final family = _urduFamilies[index - 1];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: family.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            family.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: family.letters.map((letter) {
                          return InkWell(
                            borderRadius: BorderRadius.circular(28),
                            onTap: () =>
                                _openLetterSheet(letter, family.color, allWords),
                            child: Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: family.color.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: family.color.withValues(alpha: 0.45),
                                  width: 1.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                letter,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: family.color,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
