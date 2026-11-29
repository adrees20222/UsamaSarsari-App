import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PoliciesScreen extends StatefulWidget {
  const PoliciesScreen({super.key});

  @override
  State<PoliciesScreen> createState() => _PoliciesScreenState();
}

class _PoliciesScreenState extends State<PoliciesScreen> {
  Map<String, dynamic>? _data;
  String _lang = 'ur';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final raw = await rootBundle.loadString('assets/data/policies.json');
    if (!mounted) return;
    setState(() => _data = Map<String, dynamic>.from(jsonDecode(raw) as Map));
  }

  String _stripHtml(String html) {
    return html
        .replaceAll('</p>', '\n\n')
        .replaceAll('<br>', '\n')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    final langBlock = data?[_lang] as Map<String, dynamic>?;
    final sections = (langBlock?['sections'] as List<dynamic>? ?? []);

    return Scaffold(
      appBar: AppBar(
        title: Text((langBlock?['headerTitle'] ?? 'پرائیویسی پالیسی').toString()),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'ur', label: Text('اردو')),
                ButtonSegment(value: 'en', label: Text('EN')),
              ],
              selected: {_lang},
              onSelectionChanged: (v) => setState(() => _lang = v.first),
            ),
          ),
        ],
      ),
      body: data == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (langBlock?['lastUpdated'] != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      langBlock!['lastUpdated'].toString(),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ...sections.map((s) {
                  final map = Map<String, dynamic>.from(s as Map);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (map['title'] ?? '').toString(),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _stripHtml((map['content'] ?? '').toString()),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
    );
  }
}
