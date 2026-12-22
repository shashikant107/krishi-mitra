import 'dart:convert';

import 'package:flutter/material.dart';
import 'app_language.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CropManagerPage extends StatefulWidget {
  const CropManagerPage({super.key});

  @override
  State<CropManagerPage> createState() => _CropManagerPageState();
}

class _CropManagerPageState extends State<CropManagerPage> {
  static const _storageKey = 'krishi_mitra_crops';
  static const _stages = ['Sown', 'Growing', 'Flowering', 'Ready to harvest', 'Harvested'];
  List<Map<String, dynamic>> _crops = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCrops();
  }

  Future<void> _loadCrops() async {
    final prefs = await SharedPreferences.getInstance();
    final decoded = jsonDecode(prefs.getString(_storageKey) ?? '[]') as List<dynamic>;
    if (!mounted) return;
    setState(() {
      _crops = decoded.map((item) => Map<String, dynamic>.from(item as Map)).toList();
      _loading = false;
    });
  }

  Future<void> _saveCrops() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_crops));
  }

  String _dateText(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  Future<void> _addCrop() async {
    final name = TextEditingController();
    final variety = TextEditingController();
    final formKey = GlobalKey<FormState>();
    DateTime sowing = DateTime.now();
    DateTime harvest = DateTime.now().add(const Duration(days: 90));
    String stage = _stages.first;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add new crop'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: name,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Crop name', hintText: 'e.g. Tomato'),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Enter crop name' : null,
                  ),
                  TextFormField(
                    controller: variety,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Variety (optional)'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: stage,
                    decoration: const InputDecoration(labelText: 'Current stage'),
                    items: _stages.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (v) { if (v != null) setDialogState(() => stage = v); },
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Sowing date'),
                    subtitle: Text(_dateText(sowing)),
                    trailing: const Icon(Icons.calendar_month),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: dialogContext, initialDate: sowing,
                        firstDate: DateTime(2000), lastDate: DateTime(2100),
                      );
                      if (picked != null) setDialogState(() => sowing = picked);
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Expected harvest date'),
                    subtitle: Text(_dateText(harvest)),
                    trailing: const Icon(Icons.event_available),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: dialogContext, initialDate: harvest,
                        firstDate: DateTime(2000), lastDate: DateTime(2100),
                      );
                      if (picked != null) setDialogState(() => harvest = picked);
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(tr('Cancel'))),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(dialogContext, {
                  'name': name.text.trim(),
                  'variety': variety.text.trim(),
                  'stage': stage,
                  'sowing': sowing.toIso8601String(),
                  'harvest': harvest.toIso8601String(),
                });
              },
              child: const Text('Save crop'),
            ),
          ],
        ),
      ),
    );

    name.dispose();
    variety.dispose();
    if (result == null) return;
    setState(() => _crops.insert(0, result));
    await _saveCrops();
  }

  Future<void> _changeStage(int index, String stage) async {
    setState(() => _crops[index]['stage'] = stage);
    await _saveCrops();
  }

  Future<void> _deleteCrop(int index) async {
    final removed = _crops.removeAt(index);
    setState(() {});
    await _saveCrops();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${removed['name']} removed')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Crop Manager')),
        backgroundColor: const Color(0xFF176B3A),
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCrop,
        backgroundColor: const Color(0xFF176B3A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(tr('Add crop')),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _crops.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.grass, size: 64, color: Color(0xFF176B3A)),
                        const SizedBox(height: 12),
                        const Text('No crops added yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        const Text('Add your first crop to track its variety, sowing date and harvest plan.', textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        FilledButton.icon(onPressed: _addCrop, icon: const Icon(Icons.add), label: const Text('Add your first crop')),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                  children: [
                    Text('${_crops.length} crop record(s)', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...List.generate(_crops.length, (index) {
                      final crop = _crops[index];
                      final sowing = DateTime.tryParse(crop['sowing']?.toString() ?? '') ?? DateTime.now();
                      final harvest = DateTime.tryParse(crop['harvest']?.toString() ?? '') ?? DateTime.now();
                      return Card(
                        color: Colors.white,
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: Colors.black12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const CircleAvatar(
                                    backgroundColor: Color(0xFFE5F3E7),
                                    child: Icon(Icons.grass, color: Color(0xFF176B3A)),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(crop['name']?.toString() ?? 'Crop', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                                        if ((crop['variety']?.toString() ?? '').isNotEmpty)
                                          Text(crop['variety'].toString(), style: const TextStyle(color: Colors.black54)),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Delete crop',
                                    onPressed: () => _deleteCrop(index),
                                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                  ),
                                ],
                              ),
                              const Divider(height: 22),
                              Text('Sowing: ${_dateText(sowing)}'),
                              const SizedBox(height: 4),
                              Text('Expected harvest: ${_dateText(harvest)}'),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  const Text('Stage: ', style: TextStyle(fontWeight: FontWeight.w600)),
                                  Expanded(
                                    child: DropdownButton<String>(
                                      isExpanded: true,
                                      value: _stages.contains(crop['stage']) ? crop['stage'] as String : _stages.first,
                                      items: _stages.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                                      onChanged: (v) { if (v != null) _changeStage(index, v); },
                                    ),
                                  ),
                                ],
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
