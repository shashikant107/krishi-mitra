import 'dart:convert';
import 'package:flutter/material.dart';
import 'app_language.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FarmerReportsPage extends StatefulWidget {
  const FarmerReportsPage({super.key});
  @override
  State<FarmerReportsPage> createState() => _FarmerReportsPageState();
}

class _FarmerReportsPageState extends State<FarmerReportsPage> {
  List<Map<String, dynamic>> profiles = [];
  List<Map<String, dynamic>> work = [];
  List<Map<String, dynamic>> ledger = [];
  String? selected;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> read(String key) {
      final raw = prefs.getString(key) ?? '[]';
      return (jsonDecode(raw) as List<dynamic>)
          .map((item) => Map<String, dynamic>.from(item as Map)).toList();
    }
    final p = read('farmer_profiles');
    final w = read('tractor_work_records');
    final l = read('farmer_ledger_entries');
    final allNames = <String>{};
    for (final item in p) {
      final name = item['name']?.toString().trim() ?? '';
      if (name.isNotEmpty) allNames.add(name);
    }
    for (final item in w) {
      final name = item['farmer']?.toString().trim() ?? '';
      if (name.isNotEmpty) allNames.add(name);
    }
    for (final item in l) {
      final name = item['name']?.toString().trim() ?? '';
      if (name.isNotEmpty) allNames.add(name);
    }
    if (!mounted) return;
    setState(() {
      profiles = p;
      work = w;
      ledger = l;
      final sorted = allNames.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      if (selected == null || !allNames.any((n) => n.toLowerCase() == selected!.toLowerCase())) {
        selected = sorted.isEmpty ? null : sorted.first;
      }
      loading = false;
    });
  }

  bool same(dynamic value) => value?.toString().trim().toLowerCase() == selected?.trim().toLowerCase();
  double amount(dynamic value) => (value as num?)?.toDouble() ?? 0;
  String money(num value) => '₹${value.toStringAsFixed(2)}';
  String monthKey(dynamic raw) {
    final date = DateTime.tryParse(raw?.toString() ?? '');
    return date == null ? 'Unknown date' : '${date.year}-${date.month.toString().padLeft(2, '0')}';
  }
  String monthLabel(String key) {
    if (key == 'Unknown date') return key;
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final parts = key.split('-');
    return '${months[(int.tryParse(parts[1]) ?? 1) - 1]} ${parts[0]}';
  }

  @override
  Widget build(BuildContext context) {
    final names = <String>{};
    for (final item in profiles) {
      final n = item['name']?.toString().trim() ?? '';
      if (n.isNotEmpty) names.add(n);
    }
    for (final item in work) {
      final n = item['farmer']?.toString().trim() ?? '';
      if (n.isNotEmpty) names.add(n);
    }
    for (final item in ledger) {
      final n = item['name']?.toString().trim() ?? '';
      if (n.isNotEmpty) names.add(n);
    }
    final sortedNames = names.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    final farmerWork = work.where((item) => same(item['farmer'])).toList();
    final farmerLedger = ledger.where((item) => same(item['name'])).toList();
    final tractorTotal = farmerWork.fold<double>(0, (sum, item) => sum + amount(item['total']));
    final dues = farmerLedger.where((item) => item['isPayment'] != true).fold<double>(0, (sum, item) => sum + amount(item['amount']));
    final paid = farmerLedger.where((item) => item['isPayment'] == true).fold<double>(0, (sum, item) => sum + amount(item['amount']));
    final balance = dues - paid;
    final months = <String>{};
    for (final item in [...farmerWork, ...farmerLedger]) { months.add(monthKey(item['date'])); }
    final sortedMonths = months.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Farmer-wise Reports')),
        backgroundColor: const Color(0xFF176B3A),
        foregroundColor: Colors.white,
        actions: [IconButton(onPressed: loadData, icon: const Icon(Icons.refresh), tooltip: 'Refresh')],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text('Select farmer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: selected,
                    isExpanded: true,
                    decoration: const InputDecoration(border: OutlineInputBorder(), prefixIcon: Icon(Icons.person_search)),
                    hint: const Text('Choose a farmer'),
                    items: sortedNames.map((n) => DropdownMenuItem(value: n, child: Text(n))).toList(),
                    onChanged: (value) => setState(() => selected = value),
                  ),
                  const SizedBox(height: 16),
                  if (selected == null)
                    const Card(child: Padding(padding: EdgeInsets.all(22), child: Text('Add a farmer profile, tractor job, or ledger entry to see reports here.', textAlign: TextAlign.center)))
                  else ...[
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(color: const Color(0xFF176B3A), borderRadius: BorderRadius.circular(18)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('OUTSTANDING BALANCE', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Text(money(balance), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
                        Text(balance < 0 ? 'Extra payment: ${money(balance.abs())}' : 'Due after subtracting payments', style: const TextStyle(color: Colors.white70)),
                      ]),
                    ),
                    const SizedBox(height: 10),
                    summaryCard('Tractor work charges', money(tractorTotal), '${farmerWork.length} saved job(s)', Icons.agriculture),
                    summaryCard('Total dues recorded', money(dues), 'Credit / due entries', Icons.pending_actions),
                    summaryCard('Payments received', money(paid), 'Payment entries', Icons.payments_outlined),
                    const SizedBox(height: 14),
                    const Text('Monthly report', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    if (sortedMonths.isEmpty)
                      const Card(child: Padding(padding: EdgeInsets.all(18), child: Text('No transactions recorded for this farmer yet.')))
                    else
                      ...sortedMonths.map((month) {
                        final mw = farmerWork.where((item) => monthKey(item['date']) == month).toList();
                        final ml = farmerLedger.where((item) => monthKey(item['date']) == month).toList();
                        final jobTotal = mw.fold<double>(0, (sum, item) => sum + amount(item['total']));
                        final monthDue = ml.where((item) => item['isPayment'] != true).fold<double>(0, (sum, item) => sum + amount(item['amount']));
                        final monthPaid = ml.where((item) => item['isPayment'] == true).fold<double>(0, (sum, item) => sum + amount(item['amount']));
                        return Card(
                          color: Colors.white,
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 9),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(monthLabel(month), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(height: 8),
                              monthLine('Tractor work', money(jobTotal)),
                              monthLine('Dues added', money(monthDue)),
                              monthLine('Payments received', money(monthPaid)),
                              monthLine('Ledger balance', money(monthDue - monthPaid), bold: true),
                            ]),
                          ),
                        );
                      }),
                    const SizedBox(height: 8),
                    Text('Report combines tractor work and Farmer Ledger entries for $selected.', style: const TextStyle(color: Colors.black54, fontSize: 12)),
                  ],
                ],
              ),
            ),
    );
  }

  Widget summaryCard(String title, String value, String subtitle, IconData icon) => Card(
    color: Colors.white, elevation: 0, margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      leading: CircleAvatar(backgroundColor: const Color(0xFFE5F3E7), child: Icon(icon, color: const Color(0xFF176B3A))),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF176B3A))),
    ),
  );

  Widget monthLine(String label, String value, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
      Text(value, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
    ]),
  );
}
