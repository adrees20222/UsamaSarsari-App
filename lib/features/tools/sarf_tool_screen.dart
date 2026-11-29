import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SarfToolScreen extends StatefulWidget {
  const SarfToolScreen({super.key});

  @override
  State<SarfToolScreen> createState() => _SarfToolScreenState();
}

class _SarfToolScreenState extends State<SarfToolScreen> {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://usamasarsari.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  final TextEditingController _rootCtrl = TextEditingController(text: 'نصر');
  List<String> _aqsam = [];
  List<String> _abwab = [];
  List<String> _gardans = [];
  List<String> _sighas = [];
  List<Map<String, dynamic>> _rules = [];
  List<String> _ruleCategories = [];

  String _selectedQism = 'صحیح';
  String _selectedBab = 'نصر ینصر';
  String _selectedCategory = 'سب';
  bool _stripAiraab = false;
  bool _loading = false;
  String? _error;

  String _dictMasdar = '';
  String _dictMeaning = '';
  String _dictTransitivity = '';
  List<MapEntry<String, List<String>>> _gardanEntries = [];

  static final _tashkeelRegex = RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED]');

  @override
  void initState() {
    super.initState();
    _initMetadata();
  }

  @override
  void dispose() {
    _rootCtrl.dispose();
    super.dispose();
  }

  Future<void> _initMetadata() async {
    final metaRaw = await rootBundle.loadString('assets/data/sarf_metadata.json');
    final rulesRaw = await rootBundle.loadString('assets/data/sarf_rules.json');
    final meta = jsonDecode(metaRaw) as Map<String, dynamic>;
    final rulesJson = jsonDecode(rulesRaw) as Map<String, dynamic>;

    if (!mounted) return;
    setState(() {
      _aqsam = (meta['aqsam'] as List<dynamic>).map((e) => e.toString()).toList();
      _abwab = (meta['abwab'] as List<dynamic>).map((e) => e.toString()).toList();
      _gardans = (meta['gardans'] as List<dynamic>).map((e) => e.toString()).toList();
      _sighas = (meta['sighas'] as List<dynamic>).map((e) => e.toString()).toList();
      _ruleCategories = (rulesJson['categories'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList();
      _rules = (rulesJson['rules'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (_aqsam.isNotEmpty) _selectedQism = _aqsam.first;
      if (_abwab.isNotEmpty) _selectedBab = _abwab.first;
    });
    await _fetchConjugations();
  }

  Future<void> _fetchConjugations() async {
    final root = _rootCtrl.text.replaceAll(' ', '').trim();
    if (root.length < 3) {
      setState(() => _error = 'براہ کرم کم از کم 3 حروفِ مادہ درج کریں (مثلاً نصر)۔');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/tools/sarf-tool/',
        queryParameters: {
          'action': 'get_templates',
          'qism': _selectedQism,
          'bab': _selectedBab,
          'root': root,
        },
      );
      final data = res.data;
      if (data == null || data['templates'] == null) {
        setState(() {
          _error = 'گردانیں حاصل نہیں ہو سکیں۔';
          _loading = false;
        });
        return;
      }

      final r1 = root[0];
      final r2 = root[1];
      final r3 = root[2];
      final rawTemplates = data['templates'];
      final List<MapEntry<String, List<String>>> parsed = [];

      List<String> substituteList(List<dynamic> list) {
        return list.map((cell) {
          return cell
              .toString()
              .replaceAll('{1}', r1)
              .replaceAll('{2}', r2)
              .replaceAll('{3}', r3);
        }).toList();
      }

      if (rawTemplates is Map) {
        rawTemplates.forEach((key, value) {
          if (value is List) {
            parsed.add(MapEntry(key.toString(), substituteList(value)));
          }
        });
      } else if (rawTemplates is List) {
        for (var i = 0; i < rawTemplates.length; i++) {
          final value = rawTemplates[i];
          if (value is List) {
            final title = i < _gardans.length ? _gardans[i] : 'گردان ${i + 1}';
            parsed.add(MapEntry(title, substituteList(value)));
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _gardanEntries = parsed;
        _dictMasdar = (data['dict_masdar'] ?? '').toString();
        _dictMeaning = (data['dict_meaning'] ?? '').toString();
        _dictTransitivity = (data['dict_transitivity'] ?? '').toString();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'سرور سے رابطہ یا ڈیٹا پڑھنے میں دشواری: $e';
        _loading = false;
      });
    }
  }

  String _formatWord(String w) =>
      _stripAiraab ? w.replaceAll(_tashkeelRegex, '') : w;

  bool _matchesCategory(String gardanName) {
    switch (_selectedCategory) {
      case 'سب':
        return true;
      case 'ماضی':
        return gardanName.contains('ماضی');
      case 'مضارع':
        return gardanName.contains('مضارع') ||
            gardanName.contains('نفی') ||
            gardanName.contains('لام تاکید');
      case 'امر و نہی':
        return gardanName.contains('امر') || gardanName.contains('نہی');
      case 'اسمائے مشتقہ':
        return gardanName.contains('اسم');
      case 'معروف':
        return gardanName.contains('معروف');
      case 'مجہول':
        return gardanName.contains('مجہول');
      default:
        return true;
    }
  }

  void _openRulesSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        expand: false,
        builder: (ctx, scrollCtrl) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text('صرفی قواعد (${_rules.length})',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              if (_ruleCategories.isNotEmpty)
                Text(
                  _ruleCategories.join(' • '),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  controller: scrollCtrl,
                  itemCount: _rules.length,
                  itemBuilder: (ctx, i) {
                    final r = _rules[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text((r['title'] ?? r['name'] ?? 'قاعدہ ${i + 1}').toString()),
                        subtitle: Text(
                          '${r['desc'] ?? r['description'] ?? r['note'] ?? ''}\n'
                          '${r['asl'] != null ? 'اصل: ${r['asl']} → ${r['final'] ?? ''}' : ''}'
                              .trim(),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSighaSearchSheet() {
    final searchCtrl = TextEditingController();
    List<dynamic> results = [];
    bool searching = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => DraggableScrollableSheet(
          initialChildSize: 0.8,
          maxChildSize: 0.95,
          expand: false,
          builder: (ctx, scrollCtrl) => Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text('صیغہ پوچھیں', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: searchCtrl,
                        decoration: const InputDecoration(
                          hintText: 'عربی صیغہ یا اردو معنی لکھیں...',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () async {
                        final q = searchCtrl.text.trim();
                        if (q.isEmpty) return;
                        setModalState(() => searching = true);
                        try {
                          final res = await _dio.get<dynamic>(
                            '/tools/sarf-tool/',
                            queryParameters: {'action': 'search_sigha', 'q': q},
                          );
                          final list = (res.data is Map)
                              ? (res.data['sighas'] ??
                                      res.data['results'] ??
                                      res.data['data'] ??
                                      []) as List<dynamic>
                              : (res.data as List<dynamic>? ?? []);
                          setModalState(() {
                            results = list;
                            searching = false;
                          });
                        } catch (_) {
                          setModalState(() => searching = false);
                        }
                      },
                      child: const Text('تلاش'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (searching) const LinearProgressIndicator(),
                Expanded(
                  child: results.isEmpty
                      ? const Center(child: Text('صیغہ تلاش کرنے کے لیے لفظ لکھیں۔'))
                      : ListView.builder(
                          controller: scrollCtrl,
                          itemCount: results.length,
                          itemBuilder: (ctx, i) {
                            final item = results[i];
                            if (item is Map) {
                              final word = (item['word_ar'] ?? '').toString();
                              final sigha = (item['sigha_name'] ?? '').toString();
                              final gardan = (item['gardan'] ?? '').toString();
                              final bab = (item['bab'] ?? '').toString();
                              final root = (item['root'] ?? '').toString();
                              final meaning = (item['meaning'] ?? '').toString();
                              return Card(
                                child: ListTile(
                                  title: Text(
                                    '$word — $sigha',
                                    style: const TextStyle(
                                      fontFamily: 'AlQalam',
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '$gardan • باب: $bab • مادہ: $root${meaning.isNotEmpty ? ' • $meaning' : ''}',
                                  ),
                                ),
                              );
                            }
                            return Card(
                              child: ListTile(title: Text(item.toString())),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = ['سب', 'ماضی', 'مضارع', 'امر و نہی', 'اسمائے مشتقہ', 'معروف', 'مجہول'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('علم الصرف ٹول'),
        actions: [
          IconButton(
            tooltip: 'صیغہ پوچھیں',
            icon: const Icon(Icons.manage_search),
            onPressed: _openSighaSearchSheet,
          ),
          IconButton(
            tooltip: 'صرفی قواعد',
            icon: const Icon(Icons.rule),
            onPressed: _openRulesSheet,
          ),
          IconButton(
            tooltip: _stripAiraab ? 'اعراب دکھائیں' : 'بغیر اعراب',
            icon: Icon(_stripAiraab ? Icons.font_download : Icons.font_download_off),
            onPressed: () => setState(() => _stripAiraab = !_stripAiraab),
          ),
        ],
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.fromLTRB(14, 10, 14, 6),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _rootCtrl,
                          decoration: const InputDecoration(
                            labelText: 'مادہ (3 حروف)',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 3,
                        child: DropdownButtonFormField<String>(
                          initialValue: _aqsam.contains(_selectedQism) ? _selectedQism : null,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'ہفت اقسام',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          items: _aqsam
                              .map((q) => DropdownMenuItem(value: q, child: Text(q)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedQism = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _abwab.contains(_selectedBab) ? _selectedBab : null,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'باب',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          items: _abwab
                              .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedBab = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: _loading ? null : _fetchConjugations,
                        icon: const Icon(Icons.auto_fix_high),
                        label: const Text('گردان بنائیں'),
                      ),
                    ],
                  ),
                  if (_dictMasdar.isNotEmpty || _dictMeaning.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'مصدر: $_dictMasdar  •  معنی: $_dictMeaning  •  $_dictTransitivity',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              children: categories.map((c) {
                return Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: ChoiceChip(
                    label: Text(c),
                    selected: _selectedCategory == c,
                    onSelected: (_) => setState(() => _selectedCategory = c),
                  ),
                );
              }).toList(),
            ),
          ),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
              itemCount: _gardanEntries.length,
              itemBuilder: (context, index) {
                final entry = _gardanEntries[index];
                final title = entry.key;
                if (!_matchesCategory(title)) return const SizedBox.shrink();

                final forms = entry.value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ExpansionTile(
                    initiallyExpanded: index < 2,
                    title: Text(title, style: Theme.of(context).textTheme.titleMedium),
                    trailing: IconButton(
                      icon: const Icon(Icons.copy, size: 18),
                      onPressed: () {
                        final text = '$title\n${forms.map(_formatWord).join('، ')}';
                        Clipboard.setData(ClipboardData(text: text));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('$title کاپی ہو گئی')),
                        );
                      },
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        child: Column(
                          children: List.generate(forms.length, (i) {
                            final sighaName = i < _sighas.length ? _sighas[i] : '${i + 1}';
                            return Container(
                              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Colors.grey.withValues(alpha: 0.15),
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatWord(forms[i]),
                                    style: const TextStyle(
                                      fontFamily: 'AlQalam',
                                      fontSize: 21,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    sighaName,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
