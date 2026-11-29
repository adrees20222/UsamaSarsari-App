import 'package:flutter/material.dart';
import 'arabic_roots_screen.dart';
import 'hisab_kitab_screen.dart';
import 'sarf_tool_screen.dart';
import 'urdu_barqi_qaida_screen.dart';
import 'zambeel_tool_screen.dart';

class ToolsHubScreen extends StatelessWidget {
  const ToolsHubScreen({
    super.key,
    required this.onOpenSearch,
  });

  final VoidCallback onOpenSearch;

  @override
  Widget build(BuildContext context) {
    final tools = [
      (
        title: 'علم الصرف ٹول',
        subtitle: '35 گردانیں، 45 ابواب، 13 اقسام، صیغہ تلاش اور صرفی قواعد',
        badge: 'مکمل صرفی انجن',
        icon: Icons.account_tree_outlined,
        color: const Color(0xFF0F766E),
        screen: const SarfToolScreen(),
      ),
      (
        title: 'اردو برقی قاعدہ',
        subtitle: '55 حروف اور 635 الفاظ کی صوتی و تصویری مشق',
        badge: 'آف لائن دستیاب',
        icon: Icons.abc,
        color: const Color(0xFF0D9488),
        screen: const UrduBarqiQaidaScreen(),
      ),
      (
        title: 'ایک ہزار عربی مادے',
        subtitle: '1,000 عربی مادے، مصادر اور 2,232 اردو الفاظ + فلیش کارڈ',
        badge: 'فلیش کارڈ + تلاش',
        icon: Icons.translate,
        color: const Color(0xFF4F46E5),
        screen: const ArabicRootsScreen(),
      ),
      (
        title: 'حساب کتاب ٹول',
        subtitle: 'کھاتہ بک، سامان انوینٹری، نقدی اور زکوٰۃ کیلکولیٹر',
        badge: 'مقامی محفوظ ڈیٹا',
        icon: Icons.calculate,
        color: const Color(0xFF0284C7),
        screen: const HisabKitabScreen(),
      ),
      (
        title: 'زنبیل ٹول',
        subtitle: 'اردو و عربی کتاب نویسی، ابواب اور نستعلیق پریویو',
        badge: 'تحریر و تدوین',
        icon: Icons.edit_note,
        color: const Color(0xFF9333EA),
        screen: const ZambeelToolScreen(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('ٹولز ہب — محمد اسامہ سَرسَری'),
        actions: [
          IconButton(
            tooltip: 'تلاش کریں',
            icon: const Icon(Icons.search),
            onPressed: onOpenSearch,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D9488), Color(0xFF4F46E5)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'سمارٹ اردو و عربی ٹولز',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'بغیر انتظار اور بغیر ویب ویو کے، تمام ٹولز تیز ترین نیٹو انداز میں استعمال کریں۔',
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...tools.map(
            (tool) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => tool.screen),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: tool.color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(tool.icon, color: tool.color, size: 30),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    tool.title,
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: tool.color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    tool.badge,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: tool.color,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              tool.subtitle,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
