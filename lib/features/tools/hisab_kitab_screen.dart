import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/settings/app_settings.dart';

class _LedgerEntry {
  _LedgerEntry({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.date,
    this.note = '',
    this.quantity = 1,
  });

  final String id;
  final String title;
  final double amount;
  final String type; // khata_lene, khata_dene, saman, naqdi_in, naqdi_out
  final String date;
  final String note;
  final int quantity;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'type': type,
        'date': date,
        'note': note,
        'quantity': quantity,
      };

  factory _LedgerEntry.fromJson(Map<String, dynamic> json) => _LedgerEntry(
        id: json['id'].toString(),
        title: json['title'].toString(),
        amount: (json['amount'] as num).toDouble(),
        type: json['type'].toString(),
        date: json['date'].toString(),
        note: (json['note'] ?? '').toString(),
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      );
}

class HisabKitabScreen extends ConsumerStatefulWidget {
  const HisabKitabScreen({super.key});

  @override
  ConsumerState<HisabKitabScreen> createState() => _HisabKitabScreenState();
}

class _HisabKitabScreenState extends ConsumerState<HisabKitabScreen>
    with SingleTickerProviderStateMixin {
  static const _storageKey = 'hisab_kitab_entries_v1';
  late final TabController _tabController;
  final List<_LedgerEntry> _entries = [];
  String _search = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadEntries();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadEntries() {
    final raw = ref.read(sharedPreferencesProvider).getString(_storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _entries
        ..clear()
        ..addAll(list.map((e) => _LedgerEntry.fromJson(e as Map<String, dynamic>)));
    } catch (_) {}
  }

  Future<void> _saveEntries() async {
    final encoded = jsonEncode(_entries.map((e) => e.toJson()).toList());
    await ref.read(sharedPreferencesProvider).setString(_storageKey, encoded);
  }

  double _sumByType(String type) => _entries
      .where((e) => e.type == type)
      .fold(0.0, (sum, e) => sum + (e.amount * (type == 'saman' ? e.quantity : 1)));

  Future<void> _showAddDialog(int tabIndex) async {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final noteCtrl = TextEditingController();
    String selectedType = switch (tabIndex) {
      0 => 'khata_lene',
      1 => 'saman',
      _ => 'naqdi_in',
    };

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(switch (tabIndex) {
            0 => 'نیا کھاتہ اندراج',
            1 => 'نیا سامان شامل کریں',
            _ => 'نئی نقدی انٹری',
          }),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (tabIndex == 0)
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'khata_lene', label: Text('لینے ہیں')),
                      ButtonSegment(value: 'khata_dene', label: Text('دینے ہیں')),
                    ],
                    selected: {selectedType},
                    onSelectionChanged: (v) =>
                        setDialogState(() => selectedType = v.first),
                  ),
                if (tabIndex == 2)
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'naqdi_in', label: Text('آمد')),
                      ButtonSegment(value: 'naqdi_out', label: Text('خرچ')),
                    ],
                    selected: {selectedType},
                    onSelectionChanged: (v) =>
                        setDialogState(() => selectedType = v.first),
                  ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: tabIndex == 1 ? 'سامان کا نام' : 'نام / تفصیل',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: tabIndex == 1 ? 'فی یونٹ قیمت' : 'رقم (روپے)',
                    border: const OutlineInputBorder(),
                  ),
                ),
                if (tabIndex == 1) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: qtyCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'تعداد',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'نوٹ (اختیاری)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('منسوخ'),
            ),
            FilledButton(
              onPressed: () async {
                final title = titleCtrl.text.trim();
                final amount = double.tryParse(amountCtrl.text.trim()) ?? 0;
                final qty = int.tryParse(qtyCtrl.text.trim()) ?? 1;
                if (title.isEmpty || amount <= 0) return;

                final now = DateTime.now();
                final dateStr =
                    '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

                setState(() {
                  _entries.insert(
                    0,
                    _LedgerEntry(
                      id: DateTime.now().microsecondsSinceEpoch.toString(),
                      title: title,
                      amount: amount,
                      type: selectedType,
                      date: dateStr,
                      note: noteCtrl.text.trim(),
                      quantity: qty < 1 ? 1 : qty,
                    ),
                  );
                });
                await _saveEntries();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('محفوظ کریں'),
            ),
          ],
        ),
      ),
    );
  }

  void _shareSummary() {
    final naqdi = _sumByType('naqdi_in') - _sumByType('naqdi_out');
    final stock = _sumByType('saman');
    final lene = _sumByType('khata_lene');
    final dene = _sumByType('khata_dene');
    final netWorth = naqdi + stock + lene - dene;
    final zakat = netWorth > 0 ? netWorth * 0.025 : 0.0;

    SharePlus.instance.share(
      ShareParams(
        text: 'حساب کتاب خلاصہ:\n'
            'نقدی: ${naqdi.toStringAsFixed(0)} روپے\n'
            'اسٹاک: ${stock.toStringAsFixed(0)} روپے\n'
            'لینے ہیں: ${lene.toStringAsFixed(0)} روپے\n'
            'دینے ہیں: ${dene.toStringAsFixed(0)} روپے\n'
            'کل مالیت: ${netWorth.toStringAsFixed(0)} روپے\n'
            'اندازاً زکوٰۃ (2.5%): ${zakat.toStringAsFixed(0)} روپے',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final naqdi = _sumByType('naqdi_in') - _sumByType('naqdi_out');
    final stock = _sumByType('saman');
    final lene = _sumByType('khata_lene');
    final dene = _sumByType('khata_dene');
    final netWorth = naqdi + stock + lene - dene;
    final zakat = netWorth > 0 ? netWorth * 0.025 : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('حساب کتاب ٹول'),
        actions: [
          IconButton(
            tooltip: 'خلاصہ شیئر کریں',
            icon: const Icon(Icons.share),
            onPressed: _shareSummary,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'کھاتے'),
            Tab(text: 'سامان'),
            Tab(text: 'نقدی'),
            Tab(text: 'زکوٰۃ'),
          ],
        ),
      ),
      floatingActionButton: AnimatedBuilder(
        animation: _tabController,
        builder: (context, _) {
          if (_tabController.index == 3) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            onPressed: () => _showAddDialog(_tabController.index),
            icon: const Icon(Icons.add),
            label: Text(switch (_tabController.index) {
              0 => 'نیا کھاتہ',
              1 => 'نیا سامان',
              _ => 'نئی نقدی',
            }),
          );
        },
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Row(
              children: [
                _metricCard('نقدی', naqdi, Colors.teal),
                _metricCard('اسٹاک', stock, Colors.indigo),
                _metricCard('لینے ہیں', lene, Colors.green),
                _metricCard('دینے ہیں', dene, Colors.redAccent),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: TextField(
              onChanged: (v) => setState(() => _search = v.trim()),
              decoration: InputDecoration(
                hintText: 'تلاش کریں...',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildList(['khata_lene', 'khata_dene'], 'ابھی کوئی کھاتہ نہیں ہے'),
                _buildList(['saman'], 'ابھی کوئی سامان درج نہیں ہے'),
                _buildList(['naqdi_in', 'naqdi_out'], 'ابھی کوئی نقدی اندراج نہیں ہے'),
                _buildZakatTab(netWorth, zakat),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricCard(String label, double val, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          Text(
            '${val.toStringAsFixed(0)} Rs',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<String> types, String emptyMsg) {
    final items = _entries.where((e) {
      if (!types.contains(e.type)) return false;
      if (_search.isEmpty) return true;
      return e.title.contains(_search) || e.note.contains(_search);
    }).toList();

    if (items.isEmpty) {
      return Center(
        child: Text(emptyMsg, style: Theme.of(context).textTheme.bodyLarge),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 84),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final isPositive =
            item.type == 'khata_lene' || item.type == 'naqdi_in' || item.type == 'saman';
        final badgeColor = isPositive ? Colors.green : Colors.redAccent;
        final badgeText = switch (item.type) {
          'khata_lene' => 'لینے ہیں',
          'khata_dene' => 'دینے ہیں',
          'saman' => 'تعداد: ${item.quantity}',
          'naqdi_in' => 'آمد',
          _ => 'خرچ',
        };
        final total = item.type == 'saman' ? item.amount * item.quantity : item.amount;

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text(item.title),
            subtitle: Text(
              '${item.date}${item.note.isNotEmpty ? ' • ${item.note}' : ''}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${total.toStringAsFixed(0)} Rs',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: badgeColor,
                      ),
                    ),
                    Text(badgeText, style: const TextStyle(fontSize: 12)),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () async {
                    setState(() => _entries.removeWhere((e) => e.id == item.id));
                    await _saveEntries();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildZakatTab(double netWorth, double zakat) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'زکوٰۃ کا خودکار حساب (2.5%)',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Text('کل قابلِ زکوٰۃ مالیت: ${netWorth.toStringAsFixed(0)} روپے'),
                const SizedBox(height: 6),
                Text(
                  'واجب زکوٰۃ: ${zakat.toStringAsFixed(0)} روپے',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  'یہ حساب آپ کے درج کردہ نقدی، اسٹاک اور کھاتوں (لینے ہیں منفی دینے ہیں) کی بنیاد پر نکالا گیا ہے۔',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
