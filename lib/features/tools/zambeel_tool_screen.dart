import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/settings/app_settings.dart';

class _ZambeelNote {
  _ZambeelNote({
    required this.id,
    required this.title,
    required this.content,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String content;
  final String updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'updatedAt': updatedAt,
      };

  factory _ZambeelNote.fromJson(Map<String, dynamic> json) => _ZambeelNote(
        id: json['id'].toString(),
        title: json['title'].toString(),
        content: json['content'].toString(),
        updatedAt: json['updatedAt'].toString(),
      );
}

class ZambeelToolScreen extends ConsumerStatefulWidget {
  const ZambeelToolScreen({super.key});

  @override
  ConsumerState<ZambeelToolScreen> createState() => _ZambeelToolScreenState();
}

class _ZambeelToolScreenState extends ConsumerState<ZambeelToolScreen> {
  static const _storageKey = 'zambeel_notes_v1';
  final List<_ZambeelNote> _notes = [];
  int _selectedIndex = 0;
  bool _previewMode = false;

  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController();
    _bodyCtrl = TextEditingController();
    _loadNotes();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  void _loadNotes() {
    final raw = ref.read(sharedPreferencesProvider).getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        _notes
          ..clear()
          ..addAll(list.map((e) => _ZambeelNote.fromJson(e as Map<String, dynamic>)));
      } catch (_) {}
    }
    if (_notes.isEmpty) {
      _notes.add(
        _ZambeelNote(
          id: 'default',
          title: 'میرا پہلا باب',
          content: 'عنوان: اردو اور عربی تحریر کا نمونہ\nیہاں اپنی کتاب، مضمون یا شعر تحریر کریں۔ جس سطر میں ":" ہوگا وہ پریویو میں خودکار نمایاں ہو جائے گی۔',
          updatedAt: DateTime.now().toIso8601String(),
        ),
      );
    }
    _selectNote(0);
  }

  void _selectNote(int index) {
    _selectedIndex = index;
    _titleCtrl.text = _notes[index].title;
    _bodyCtrl.text = _notes[index].content;
  }

  Future<void> _saveCurrent() async {
    if (_notes.isEmpty) return;
    _notes[_selectedIndex] = _ZambeelNote(
      id: _notes[_selectedIndex].id,
      title: _titleCtrl.text.trim().isEmpty ? 'بلا عنوان' : _titleCtrl.text.trim(),
      content: _bodyCtrl.text,
      updatedAt: DateTime.now().toIso8601String(),
    );
    await ref
        .read(sharedPreferencesProvider)
        .setString(_storageKey, jsonEncode(_notes.map((e) => e.toJson()).toList()));
  }

  Future<void> _addNewChapter() async {
    await _saveCurrent();
    setState(() {
      _notes.add(
        _ZambeelNote(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: 'نیا باب ${_notes.length + 1}',
          content: '',
          updatedAt: DateTime.now().toIso8601String(),
        ),
      );
      _selectNote(_notes.length - 1);
    });
    await _saveCurrent();
  }

  @override
  Widget build(BuildContext context) {
    final wordsCount = _bodyCtrl.text.trim().isEmpty
        ? 0
        : _bodyCtrl.text.trim().split(RegExp(r'\s+')).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('زنبیل تحریر ٹول'),
        actions: [
          IconButton(
            tooltip: _previewMode ? 'ایڈیٹ موڈ' : 'پریویو موڈ',
            icon: Icon(_previewMode ? Icons.edit : Icons.visibility),
            onPressed: () async {
              await _saveCurrent();
              setState(() => _previewMode = !_previewMode);
            },
          ),
          IconButton(
            tooltip: 'شیئر کریں',
            icon: const Icon(Icons.share),
            onPressed: () {
              SharePlus.instance.share(
                ShareParams(text: '${_titleCtrl.text}\n\n${_bodyCtrl.text}'),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _notes.length + 1,
              itemBuilder: (context, index) {
                if (index == _notes.length) {
                  return ActionChip(
                    avatar: const Icon(Icons.add, size: 18),
                    label: const Text('نیا باب'),
                    onPressed: _addNewChapter,
                  );
                }
                final selected = index == _selectedIndex;
                return Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    label: Text(_notes[index].title),
                    selected: selected,
                    onSelected: (_) async {
                      await _saveCurrent();
                      setState(() => _selectNote(index));
                    },
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الفاظ: $wordsCount  •  حروف: ${_bodyCtrl.text.length}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  'خودکار محفوظ',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.primary),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: _previewMode
                ? ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      Text(
                        _titleCtrl.text,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 14),
                      ..._bodyCtrl.text.split('\n').map((line) {
                        final isHeading = line.contains(':');
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            line,
                            style: isHeading
                                ? Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                    )
                                : Theme.of(context).textTheme.bodyLarge,
                          ),
                        );
                      }),
                    ],
                  )
                : Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    child: Column(
                      children: [
                        TextField(
                          controller: _titleCtrl,
                          onChanged: (_) => _saveCurrent(),
                          decoration: const InputDecoration(
                            hintText: 'باب کا عنوان...',
                            border: InputBorder.none,
                          ),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const Divider(),
                        Expanded(
                          child: TextField(
                            controller: _bodyCtrl,
                            onChanged: (_) {
                              setState(() {});
                              _saveCurrent();
                            },
                            maxLines: null,
                            expands: true,
                            textAlignVertical: TextAlignVertical.top,
                            decoration: const InputDecoration(
                              hintText: 'یہاں تحریر شروع کریں...',
                              border: InputBorder.none,
                            ),
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
