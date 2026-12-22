import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FarmerLedgerPage extends StatefulWidget {
  const FarmerLedgerPage({super.key});

  @override
  State<FarmerLedgerPage> createState() => _FarmerLedgerPageState();
}

class _FarmerLedgerPageState extends State<FarmerLedgerPage> {
  final _nameController = TextEditingController();
  final _noteController = TextEditingController();
  final _amountController = TextEditingController();
  List<Map<String, dynamic>> _entries = [];
  bool _loading = true;
  bool _isPayment = false;

  static const _storageKey = 'farmer_ledger_entries';

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey) ?? '[]';
    final decoded = jsonDecode(raw) as List<dynamic>;
    if (!mounted) return;
    setState(() {
      _entries = decoded
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList()
          .reversed
          .toList();
      _loading = false;
    });
  }

  Future<void> _persistEntries(List<Map<String, dynamic>> newestFirst) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(newestFirst.reversed.toList()));
  }

  double get _totalDue => _entries.fold<double>(
        0,
        (sum, entry) => sum + ((entry['isPayment'] == true ? -1 : 1) * (entry['amount'] as num).toDouble()),
      );

  String _money(num amount) => '₹${amount.toStringAsFixed(2)}';

  Future<void> _showAddEntry() async {
    _nameController.clear();
    _noteController.clear();
    _amountController.clear();
    _isPayment = false;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 12,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(22),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('New ledger entry', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Farmer name', prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _noteController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Work / note (optional)', prefixIcon: Icon(Icons.notes), border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Amount (₹)', prefixIcon: Icon(Icons.currency_rupee), border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 14),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('Credit / Due'), icon: Icon(Icons.add_circle_outline)),
                      ButtonSegment(value: true, label: Text('Payment received'), icon: Icon(Icons.check_circle_outline)),
                    ],
                    selected: {_isPayment},
                    onSelectionChanged: (value) => setSheetState(() => _isPayment = value.first),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () async {
                      final name = _nameController.text.trim();
                      final amount = double.tryParse(_amountController.text.trim());
                      if (name.isEmpty || amount == null || amount <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Enter a farmer name and a valid amount.')),
                        );
                        return;
                      }
                      Navigator.of(sheetContext).pop(true);
                    },
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF176B3A), padding: const EdgeInsets.symmetric(vertical: 14)),
                    child: const Text('Save ledger entry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (saved != true || !mounted) return;
    final amount = double.parse(_amountController.text.trim());
    final entry = <String, dynamic>{
      'name': _nameController.text.trim(),
      'note': _noteController.text.trim(),
      'amount': amount,
      'isPayment': _isPayment,
      'date': DateTime.now().toIso8601String(),
    };
    final updated = [entry, ..._entries];
    await _persistEntries(updated);
    if (!mounted) return;
    setState(() => _entries = updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ledger entry saved.')),
    );
  }

  Future<void> _deleteEntry(int index) async {
    final entry = _entries[index];
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this entry?'),
        content: Text('Delete the ledger entry for ${entry['name']}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;
    final updated = [..._entries]..removeAt(index);
    await _persistEntries(updated);
    if (!mounted) return;
    setState(() => _entries = updated);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Farmer Ledger'),
        backgroundColor: const Color(0xFF176B3A),
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddEntry,
        backgroundColor: const Color(0xFF176B3A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add entry'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: const Color(0xFF176B3A), borderRadius: BorderRadius.circular(18)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TOTAL OUTSTANDING', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(_money(_totalDue), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('Due amount after subtracting payments received', style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Farmer transactions', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          if (_loading)
            const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
          else if (_entries.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: const Column(
                children: [
                  Icon(Icons.receipt_long, size: 42, color: Color(0xFF176B3A)),
                  SizedBox(height: 10),
                  Text('No ledger entries yet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 5),
                  Text('Add a due amount or record a payment received from a farmer.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
                ],
              ),
            )
          else
            ..._entries.asMap().entries.map((item) {
              final index = item.key;
              final entry = item.value;
              final payment = entry['isPayment'] == true;
              final date = DateTime.tryParse(entry['date']?.toString() ?? '');
              final dateText = date == null ? '' : '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
              final amount = (entry['amount'] as num).toDouble();
              return Card(
                color: Colors.white,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 9),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: payment ? const Color(0xFFE5F3E7) : const Color(0xFFFFF0D9),
                    child: Icon(payment ? Icons.call_received : Icons.pending_actions, color: payment ? const Color(0xFF176B3A) : Colors.orange.shade800),
                  ),
                  title: Text(entry['name']?.toString() ?? 'Farmer', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text([
                    if ((entry['note']?.toString() ?? '').isNotEmpty) entry['note'].toString(),
                    dateText,
                    payment ? 'Payment received' : 'Credit / Due',
                  ].join(' • ')),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${payment ? '+' : ''}${_money(amount)}', style: TextStyle(fontWeight: FontWeight.bold, color: payment ? const Color(0xFF176B3A) : Colors.deepOrange)),
                      IconButton(tooltip: 'Delete entry', onPressed: () => _deleteEntry(index), icon: const Icon(Icons.delete_outline, size: 20)),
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
