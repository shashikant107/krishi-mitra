import 'dart:convert';

import 'package:flutter/material.dart';
import 'app_language.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WorkHistoryPage extends StatefulWidget {
  const WorkHistoryPage({super.key});

  @override
  State<WorkHistoryPage> createState() => _WorkHistoryPageState();
}

class _WorkHistoryPageState extends State<WorkHistoryPage> {
  static const _storageKey = 'tractor_work_records';
  List<Map<String, dynamic>> _records = [];
  bool _loading = true;
  final _searchController = TextEditingController();

  double get _total => _records.fold<double>(
        0,
        (sum, item) => sum + ((item['total'] as num?)?.toDouble() ?? 0),
      );

  String _money(num value) => '₹${value.toStringAsFixed(2)}';

  @override
  void initState() {
    super.initState();
    _loadRecords();
    _searchController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  Future<void> _loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey) ?? '[]';
    final decoded = jsonDecode(raw) as List<dynamic>;
    if (!mounted) return;
    setState(() {
      _records = decoded
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList()
          .reversed
          .toList();
      _loading = false;
    });
  }

  Future<void> _deleteRecord(int index) async {
    final record = _records[index];
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete work record?'),
        content: Text('Delete the tractor work saved for ${record['farmer'] ?? 'this farmer'}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(tr('Cancel'))),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(tr('Delete'))),
        ],
      ),
    );
    if (confirm != true) return;
    final updated = [..._records]..removeAt(index);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(updated.reversed.toList()));
    if (!mounted) return;
    setState(() => _records = updated);
  }

  String _dateText(dynamic raw) {
    final date = DateTime.tryParse(raw?.toString() ?? '');
    if (date == null) return 'Date not available';
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final visible = _records.asMap().entries.where((item) {
      final farmer = item.value['farmer']?.toString().toLowerCase() ?? '';
      return farmer.contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Work History')),
        backgroundColor: const Color(0xFF176B3A),
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF176B3A),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.agriculture, color: Colors.white, size: 42),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('TOTAL TRACTOR WORK', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 5),
                            Text(_money(_total), style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.bold)),
                            Text('${_records.length} saved job(s)', style: const TextStyle(color: Colors.white70)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Search farmer name',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 18),
                Text('Saved jobs (${visible.length})', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                if (_records.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: const Column(
                      children: [
                        Icon(Icons.history, size: 48, color: Color(0xFF176B3A)),
                        SizedBox(height: 10),
                        Text('No work history yet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                        SizedBox(height: 5),
                        Text('Save a tractor job in Tractor Calculator and it will appear here.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
                      ],
                    ),
                  )
                else if (visible.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(22),
                    child: Center(child: Text('No farmer found.')),
                  )
                else
                  ...visible.map((item) {
                    final index = item.key;
                    final record = item.value;
                    final hours = (record['hours'] as num?)?.toString() ?? '0';
                    final rate = (record['rate'] as num?)?.toDouble() ?? 0;
                    final total = (record['total'] as num?)?.toDouble() ?? 0;
                    return Card(
                      color: Colors.white,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 9),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFE5F3E7),
                          child: Icon(Icons.agriculture, color: Color(0xFF176B3A)),
                        ),
                        title: Text(record['farmer']?.toString() ?? 'Farmer', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('$hours hours × ${_money(rate)} / hour\n${_dateText(record['date'])}'),
                        isThreeLine: true,
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(_money(total), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF176B3A))),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: 'Delete record',
                              onPressed: () => _deleteRecord(index),
                              icon: const Icon(Icons.delete_outline, size: 20),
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
