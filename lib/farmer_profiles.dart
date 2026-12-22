import 'dart:convert';

import 'package:flutter/material.dart';
import 'app_language.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FarmerProfilesPage extends StatefulWidget {
  const FarmerProfilesPage({super.key});

  @override
  State<FarmerProfilesPage> createState() => _FarmerProfilesPageState();
}

class _FarmerProfilesPageState extends State<FarmerProfilesPage> {
  static const _storageKey = 'farmer_profiles';
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _farmers = [];
  bool _loading = true;

  List<Map<String, dynamic>> get _filteredFarmers {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _farmers;
    return _farmers.where((farmer) => ['name', 'phone', 'village', 'address']
        .any((key) => (farmer[key]?.toString() ?? '').toLowerCase().contains(query))).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadFarmers();
  }

  Future<void> _loadFarmers() async {
    final prefs = await SharedPreferences.getInstance();
    final decoded = jsonDecode(prefs.getString(_storageKey) ?? '[]') as List<dynamic>;
    if (!mounted) return;
    setState(() {
      _farmers = decoded.map((item) => Map<String, dynamic>.from(item as Map)).toList();
      _loading = false;
    });
  }

  Future<void> _persist(List<Map<String, dynamic>> farmers) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(farmers));
  }

  Future<void> _showFarmerForm({Map<String, dynamic>? existing, int? index}) async {
    final name = TextEditingController(text: existing?['name']?.toString() ?? '');
    final phone = TextEditingController(text: existing?['phone']?.toString() ?? '');
    final village = TextEditingController(text: existing?['village']?.toString() ?? '');
    final address = TextEditingController(text: existing?['address']?.toString() ?? '');
    final formKey = GlobalKey<FormState>();

    final result = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(sheetContext).viewInsets.bottom + 16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Theme.of(sheetContext).scaffoldBackgroundColor, borderRadius: BorderRadius.circular(22)),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(existing == null ? 'Add farmer' : 'Edit farmer', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextFormField(controller: name, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Farmer name *', prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder()), validator: (v) => v == null || v.trim().isEmpty ? 'Enter farmer name' : null),
                  const SizedBox(height: 12),
                  TextFormField(controller: phone, keyboardType: TextInputType.phone, maxLength: 10, decoration: const InputDecoration(labelText: 'Mobile number', prefixIcon: Icon(Icons.phone_outlined), border: OutlineInputBorder(), counterText: ''), validator: (v) { final p = v?.trim() ?? ''; return p.isNotEmpty && !(p.length == 10 && p.codeUnits.every((c) => c >= 48 && c <= 57)) ? 'Enter a valid 10-digit mobile number' : null; }),
                  const SizedBox(height: 12),
                  TextFormField(controller: village, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Village', prefixIcon: Icon(Icons.location_city_outlined), border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  TextFormField(controller: address, textCapitalization: TextCapitalization.sentences, maxLines: 2, decoration: const InputDecoration(labelText: 'Address (optional)', prefixIcon: Icon(Icons.home_outlined), border: OutlineInputBorder())),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;
                      Navigator.of(sheetContext).pop({'name': name.text.trim(), 'phone': phone.text.trim(), 'village': village.text.trim(), 'address': address.text.trim()});
                    },
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF176B3A), padding: const EdgeInsets.symmetric(vertical: 14)),
                    icon: const Icon(Icons.save_outlined),
                    label: Text(existing == null ? 'Save farmer' : 'Update farmer'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    name.dispose();
    phone.dispose();
    village.dispose();
    address.dispose();
    if (result == null || !mounted) return;
    final updated = [..._farmers];
    if (index == null) {
      updated.add({...result, 'createdAt': DateTime.now().toIso8601String()});
    } else {
      updated[index] = {...updated[index], ...result};
    }
    await _persist(updated);
    if (!mounted) return;
    setState(() => _farmers = updated);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(index == null ? 'Farmer saved.' : 'Farmer updated.')));
  }

  Future<void> _deleteFarmer(int index) async {
    final farmer = _farmers[index];
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete farmer?'),
        content: Text('Delete ' + (farmer['name']?.toString() ?? 'this farmer') + ' from your farmer profiles?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('Cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('Delete'))),
        ],
      ),
    );
    if (confirmed != true) return;
    final updated = [..._farmers]..removeAt(index);
    await _persist(updated);
    if (!mounted) return;
    setState(() => _farmers = updated);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _filteredFarmers;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Farmer Profiles')), backgroundColor: const Color(0xFF176B3A), foregroundColor: Colors.white),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _showFarmerForm(), backgroundColor: const Color(0xFF176B3A), foregroundColor: Colors.white, icon: const Icon(Icons.person_add_alt_1), label: Text(tr('Add farmer'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(hintText: 'Search name, mobile or village', prefixIcon: const Icon(Icons.search), suffixIcon: _searchController.text.isEmpty ? null : IconButton(onPressed: () { _searchController.clear(); setState(() {}); }, icon: const Icon(Icons.close)), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
            ),
          ),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6), child: Row(children: [const Icon(Icons.people_alt_outlined, color: Color(0xFF176B3A)), const SizedBox(width: 8), Text(_farmers.length.toString() + ' farmers saved', style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black54))])),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : visible.isEmpty
                    ? Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.person_search_outlined, size: 54, color: Color(0xFF176B3A)), const SizedBox(height: 12), Text(_farmers.isEmpty ? 'No farmer profiles yet' : 'No matching farmers found', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), const SizedBox(height: 6), const Text('Save farmer details here to find them quickly later.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54))])))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                        itemCount: visible.length,
                        itemBuilder: (context, visibleIndex) {
                          final farmer = visible[visibleIndex];
                          final index = _farmers.indexOf(farmer);
                          final details = <String>[
                            if ((farmer['phone']?.toString() ?? '').isNotEmpty) farmer['phone'].toString(),
                            if ((farmer['village']?.toString() ?? '').isNotEmpty) farmer['village'].toString(),
                            if ((farmer['address']?.toString() ?? '').isNotEmpty) farmer['address'].toString(),
                          ];
                          return Card(
                            color: Colors.white,
                            elevation: 0,
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Colors.black12)),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                              leading: const CircleAvatar(backgroundColor: Color(0xFFE5F3E7), child: Icon(Icons.person, color: Color(0xFF176B3A))),
                              title: Text(farmer['name']?.toString() ?? 'Farmer', style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Padding(padding: const EdgeInsets.only(top: 5), child: Text(details.isEmpty ? 'No contact details added' : details.join(' • '))),
                              trailing: PopupMenuButton<String>(
                                onSelected: (action) {
                                  if (action == 'edit') _showFarmerForm(existing: farmer, index: index);
                                  if (action == 'delete') _deleteFarmer(index);
                                },
                                itemBuilder: (_) => [const PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'delete', child: Text(tr('Delete')))],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
