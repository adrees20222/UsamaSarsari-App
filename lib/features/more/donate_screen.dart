import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class DonateScreen extends StatelessWidget {
  const DonateScreen({super.key});

  void _copy(BuildContext context, String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label کاپی ہو گیا: $value'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accounts = [
      (
        name: 'EasyPaisa',
        title: 'Usama',
        number: '03332837628',
        extra: '',
        color: const Color(0xFF16A34A),
      ),
      (
        name: 'JazzCash',
        title: 'Usama',
        number: '03042215717',
        extra: '',
        color: const Color(0xFFDC2626),
      ),
      (
        name: 'NayaPay',
        title: 'Usama',
        number: '03042215717',
        extra: '',
        color: const Color(0xFFEA580C),
      ),
      (
        name: 'Meezan Bank',
        title: 'Usama Rafiq',
        number: '99560102877807',
        extra: 'PK27MEZN0099560102877807',
        color: const Color(0xFF4F46E5),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('تعاون (Donate)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFF0F766E),
            child: const Padding(
              padding: EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'علمی و ادبی کام میں تعاون فرمائیں',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'اگر آپ کو ہماری ویب سائٹ (usamasarsari.com) اور ایپ کا کام پسند آیا ہے تو حسبِ سہولت تعاون کی درخواست ہے۔',
                    style: TextStyle(color: Colors.white, fontSize: 15),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ...accounts.map(
            (acc) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          acc.name,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(color: acc.color),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () =>
                              _copy(context, acc.name, acc.number),
                          icon: const Icon(Icons.copy, size: 18),
                          label: const Text('نمبر کاپی'),
                        ),
                      ],
                    ),
                    Text('اکاؤنٹ ٹائٹل: ${acc.title}'),
                    Text(
                      'اکاؤنٹ نمبر: ${acc.number}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (acc.extra.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'IBAN: ${acc.extra}',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          IconButton(
                            tooltip: 'IBAN کاپی کریں',
                            icon: const Icon(Icons.copy, size: 18),
                            onPressed: () =>
                                _copy(context, 'IBAN', acc.extra),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => launchUrl(
              Uri.parse('https://wa.me/923332837628'),
              mode: LaunchMode.externalApplication,
            ),
            icon: const Icon(Icons.chat),
            label: const Text('واٹس ایپ پر رسید یا رابطہ کریں (03332837628)'),
          ),
        ],
      ),
    );
  }
}
