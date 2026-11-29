import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/widgets/in_app_web_screen.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  Map<String, dynamic>? _data;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final raw = await rootBundle.loadString('assets/data/about.json');
    if (!mounted) return;
    setState(() => _data = Map<String, dynamic>.from(jsonDecode(raw) as Map));
  }

  String _stripHtml(String html) {
    return html
        .replaceAll('<br>', '\n')
        .replaceAll('<br/>', '\n')
        .replaceAll('<br />', '\n')
        .replaceAll('</p>', '\n\n')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return Scaffold(
      appBar: AppBar(title: const Text('تعارف — محمد اسامہ سَرسَری')),
      body: data == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ExpansionTile(
                    initiallyExpanded: true,
                    title: Text(
                      'تعارف (حالاتِ زندگی و تعلیم)',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Text(
                          _stripHtml((data['intro_text'] ?? '').toString()),
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  child: ExpansionTile(
                    title: Text(
                      'میرا مسلک (مسلکِ اعتدال)',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Text(
                          _stripHtml((data['maslak_text'] ?? '').toString()),
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                ...(data['sections'] as List<dynamic>? ?? []).map((sec) {
                  final map = Map<String, dynamic>.from(sec as Map);
                  final links = (map['links'] as List<dynamic>? ?? [])
                      .map((e) => Map<String, dynamic>.from(e as Map))
                      .where((l) {
                    final u = (l['url'] ?? '').toString().toLowerCase();
                    return !u.contains('urducha.com') &&
                        !u.contains('kitab.online');
                  }).toList();
                  if (links.isEmpty) return const SizedBox.shrink();

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (map['title'] ?? '').toString(),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          ...links.map((l) {
                            final label = (l['label'] ?? '').toString();
                            final url = (l['url'] ?? '').toString();
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(label),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        InAppWebScreen(title: label, url: url),
                                  ),
                                );
                              },
                            );
                          }),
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
