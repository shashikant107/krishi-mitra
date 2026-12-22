import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_language.dart';

class FarmerLandRecordsPage extends StatefulWidget {
  const FarmerLandRecordsPage({super.key});
  @override
  State<FarmerLandRecordsPage> createState() => _FarmerLandRecordsPageState();
}

class _FarmerLandRecordsPageState extends State<FarmerLandRecordsPage> {
  static const _storageKey = 'farmer_land_records';
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _records = [];
  bool _loading = true;

  List<Map<String, dynamic>> get _visibleRecords {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _records;
    return _records.where((record) => ['survey','village','district','crop','notes','ownerType']
      .any((key) => (record[key]?.toString() ?? '').toLowerCase().contains(query))).toList();
  }

  double get _totalGuntas => _records.fold<double>(0, (sum, record) =>
    sum + ((record['acres'] as num?)?.toDouble() ?? 0) * 40 +
    ((record['guntas'] as num?)?.toDouble() ?? 0));

  @override
  void initState() { super.initState(); _loadRecords(); }

  Future<void> _loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final decoded = jsonDecode(prefs.getString(_storageKey) ?? '[]') as List<dynamic>;
    if (!mounted) return;
    setState(() {
      _records = decoded.map((item) => Map<String, dynamic>.from(item as Map)).toList();
      _loading = false;
    });
  }

  Future<void> _persist(List<Map<String, dynamic>> records) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(records));
  }

  String _number(double value) => value == value.roundToDouble()
    ? value.toInt().toString() : value.toStringAsFixed(2);

  String _areaText(Map<String, dynamic> record) =>
    _number((record['acres'] as num?)?.toDouble() ?? 0) + ' acres • ' +
    _number((record['guntas'] as num?)?.toDouble() ?? 0) + ' guntas';

  Future<void> _showForm({Map<String, dynamic>? existing, int? index}) async {
    final survey = TextEditingController(text: existing?['survey']?.toString() ?? '');
    final village = TextEditingController(text: existing?['village']?.toString() ?? '');
    final district = TextEditingController(text: existing?['district']?.toString() ?? '');
    final acres = TextEditingController(text: existing?['acres']?.toString() ?? '0');
    final guntas = TextEditingController(text: existing?['guntas']?.toString() ?? '0');
    final crop = TextEditingController(text: existing?['crop']?.toString() ?? '');
    final notes = TextEditingController(text: existing?['notes']?.toString() ?? '');
    final formKey = GlobalKey<FormState>();
    String ownerType = existing?['ownerType']?.toString() ?? 'Owned';

    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context, isScrollControlled: true, useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(sheetContext).viewInsets.bottom + 16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Theme.of(sheetContext).scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(22)),
            child: Form(key: formKey, child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(tr(existing == null ? 'Add land record' : 'Edit land record'),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextFormField(controller: survey, textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(labelText: tr('Survey number') + ' *',
                    prefixIcon: const Icon(Icons.numbers), border: const OutlineInputBorder()),
                  validator: (v) => v == null || v.trim().isEmpty ? tr('Enter survey number') : null),
                const SizedBox(height: 12),
                TextFormField(controller: village, textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: tr('Village'), prefixIcon: const Icon(Icons.location_city_outlined), border: const OutlineInputBorder())),
                const SizedBox(height: 12),
                TextFormField(controller: district, textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: tr('District'), prefixIcon: const Icon(Icons.map_outlined), border: const OutlineInputBorder())),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: TextFormField(controller: acres,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: tr('Area (acres)'), border: const OutlineInputBorder()),
                    validator: (v) {
                      final n = double.tryParse(v?.trim() ?? '');
                      final g = double.tryParse(guntas.text.trim()) ?? 0;
                      return n == null || n < 0 || (n == 0 && g <= 0) ? tr('Enter a valid area') : null;
                    })),
                  const SizedBox(width: 10),
                  Expanded(child: TextFormField(controller: guntas,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: tr('Area (guntas)'), border: const OutlineInputBorder()),
                    validator: (v) {
                      final n = double.tryParse(v?.trim() ?? '');
                      return n == null || n < 0 || n >= 40 ? tr('Enter a valid area') : null;
                    })),
                ]),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: ownerType,
                  decoration: InputDecoration(labelText: tr('Ownership type'),
                    prefixIcon: const Icon(Icons.verified_user_outlined), border: const OutlineInputBorder()),
                  items: [
                    DropdownMenuItem(value: 'Owned', child: Text(tr('Owned'))),
                    DropdownMenuItem(value: 'Leased', child: Text(tr('Leased'))),
                  ],
                  onChanged: (value) => setSheetState(() => ownerType = value ?? 'Owned')),
                const SizedBox(height: 12),
                TextFormField(controller: crop, textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: tr('Crop grown'), prefixIcon: const Icon(Icons.grass), border: const OutlineInputBorder())),
                const SizedBox(height: 12),
                TextFormField(controller: notes, maxLines: 2,
                  decoration: InputDecoration(labelText: tr('Notes (optional)'), prefixIcon: const Icon(Icons.notes), border: const OutlineInputBorder())),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    Navigator.of(sheetContext).pop({
                      'survey': survey.text.trim(), 'village': village.text.trim(),
                      'district': district.text.trim(), 'acres': double.parse(acres.text.trim()),
                      'guntas': double.parse(guntas.text.trim()), 'ownerType': ownerType,
                      'crop': crop.text.trim(), 'notes': notes.text.trim(),
                    });
                  },
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF176B3A), padding: const EdgeInsets.symmetric(vertical: 14)),
                  icon: const Icon(Icons.save_outlined),
                  label: Text(tr(existing == null ? 'Save land record' : 'Update land record'))),
              ]),
            )),
          ),
        ),
      ),
    );

    for (final c in [survey,village,district,acres,guntas,crop,notes]) { c.dispose(); }
    if (result == null || !mounted) return;
    final updated = [..._records];
    if (index == null) updated.add({...result, 'createdAt': DateTime.now().toIso8601String()});
    else updated[index] = {...updated[index], ...result};
    await _persist(updated);
    if (!mounted) return;
    setState(() => _records = updated);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(tr(index == null ? 'Land record saved.' : 'Land record updated.'))));
  }

  Future<void> _deleteRecord(int index) async {
    final record = _records[index];
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text(tr('Delete land record?')),
      content: Text(tr('Survey number') + ': ' + record['survey'].toString()),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('Cancel'))),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('Delete'))),
      ]));
    if (confirmed != true) return;
    final updated = [..._records]..removeAt(index);
    await _persist(updated);
    if (mounted) setState(() => _records = updated);
  }

  @override
  void dispose() { _searchController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final visible = _visibleRecords;
    final wholeAcres = (_totalGuntas / 40).floor();
    final remainder = _totalGuntas - wholeAcres * 40;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Farmer Land Records')),
        backgroundColor: const Color(0xFF176B3A), foregroundColor: Colors.white),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm(), backgroundColor: const Color(0xFF176B3A),
        foregroundColor: Colors.white, icon: const Icon(Icons.add_location_alt_outlined),
        label: Text(tr('Add land record'))),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16,16,16,8), child: TextField(
          controller: _searchController, onChanged: (_) => setState(() {}),
          decoration: InputDecoration(hintText: tr('Search survey, village or crop'),
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchController.text.isEmpty ? null : IconButton(
              onPressed: () { _searchController.clear(); setState(() {}); }, icon: const Icon(Icons.close)),
            filled: true, fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)))),
        Padding(padding: const EdgeInsets.fromLTRB(16,4,16,10), child: Container(
          width: double.infinity, padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFFE5F3E7), borderRadius: BorderRadius.circular(16)),
          child: Row(children: [
            const Icon(Icons.landscape_outlined, color: Color(0xFF176B3A), size: 30),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('Total registered area'), style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600)),
              const SizedBox(height: 3),
              Text(_number(wholeAcres.toDouble()) + ' acres • ' + _number(remainder) + ' guntas',
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFF176B3A))),
              Text(_records.length.toString() + ' ' + tr('Land records').toLowerCase(),
                style: const TextStyle(color: Colors.black54, fontSize: 12)),
            ])),
          ]))),
        Expanded(child: _loading ? const Center(child: CircularProgressIndicator())
          : visible.isEmpty ? Center(child: Padding(padding: const EdgeInsets.all(28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.map_outlined, size: 54, color: Color(0xFF176B3A)),
              const SizedBox(height: 12),
              Text(_records.isEmpty ? tr('No land records yet') : tr('No results found'),
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(tr('Add your first land record'), textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54)),
            ])))
          : ListView.builder(padding: const EdgeInsets.fromLTRB(16,2,16,90),
            itemCount: visible.length, itemBuilder: (context, visibleIndex) {
              final record = visible[visibleIndex];
              final index = _records.indexOf(record);
              final location = [record['village'],record['district']]
                .where((v) => v != null && v.toString().isNotEmpty).join(', ');
              final crop = record['crop']?.toString() ?? '';
              final notes = record['notes']?.toString() ?? '';
              return Card(color: Colors.white, elevation: 0, margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Colors.black12)),
                child: Padding(padding: const EdgeInsets.fromLTRB(14,8,4,8),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const CircleAvatar(backgroundColor: Color(0xFFE5F3E7),
                        child: Icon(Icons.landscape, color: Color(0xFF176B3A))),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(tr('Survey number') + ': ' + record['survey'].toString(),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        if (location.isNotEmpty) Text(location, style: const TextStyle(color: Colors.black54)),
                      ])),
                      PopupMenuButton<String>(onSelected: (action) {
                        if (action == 'edit') _showForm(existing: record, index: index);
                        if (action == 'delete') _deleteRecord(index);
                      }, itemBuilder: (_) => [
                        PopupMenuItem(value: 'edit', child: Text(tr('Edit'))),
                        PopupMenuItem(value: 'delete', child: Text(tr('Delete'))),
                      ]),
                    ]),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 6, children: [
                      Chip(avatar: const Icon(Icons.square_foot, size: 17), label: Text(_areaText(record))),
                      Chip(avatar: const Icon(Icons.verified_user_outlined, size: 17),
                        label: Text(tr(record['ownerType']?.toString() ?? 'Owned'))),
                      if (crop.isNotEmpty) Chip(avatar: const Icon(Icons.grass, size: 17), label: Text(crop)),
                    ]),
                    if (notes.isNotEmpty) Padding(padding: const EdgeInsets.only(left:4,bottom:5),
                      child: Text(notes, style: const TextStyle(color: Colors.black54))),
                  ])));
            })),
      ]),
    );
  }
}
