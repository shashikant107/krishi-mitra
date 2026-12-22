import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A farmer name field with quick selection from saved Farmer Profiles.
/// Users can still type a name that is not in the saved profiles.
class FarmerNameInput extends StatefulWidget {
  const FarmerNameInput({
    super.key,
    required this.controller,
    required this.labelText,
    this.isFormField = false,
    this.validator,
  });

  final TextEditingController controller;
  final String labelText;
  final bool isFormField;
  final String? Function(String?)? validator;

  @override
  State<FarmerNameInput> createState() => _FarmerNameInputState();
}

class _FarmerNameInputState extends State<FarmerNameInput> {
  List<String> _farmerNames = [];

  @override
  void initState() {
    super.initState();
    _loadFarmerNames();
  }

  Future<void> _loadFarmerNames() async {
    final prefs = await SharedPreferences.getInstance();
    final decoded = jsonDecode(prefs.getString('farmer_profiles') ?? '[]') as List<dynamic>;
    final names = decoded
        .map((item) => (item as Map)['name']?.toString().trim() ?? '')
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    if (!mounted) return;
    setState(() => _farmerNames = names);
  }

  Future<void> _chooseFarmer() async {
    await _loadFarmerNames();
    if (!mounted) return;
    if (_farmerNames.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No saved farmers yet. Add farmers in Farmer Profiles, or type a name here.')),
      );
      return;
    }
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 12),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Text('Select a saved farmer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            ..._farmerNames.map((name) => ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE5F3E7),
                    child: Icon(Icons.person, color: Color(0xFF176B3A)),
                  ),
                  title: Text(name),
                  onTap: () => Navigator.of(sheetContext).pop(name),
                )),
          ],
        ),
      ),
    );
    if (selected != null && mounted) {
      widget.controller.text = selected;
    }
  }

  @override
  Widget build(BuildContext context) {
    final decoration = InputDecoration(
      labelText: widget.labelText,
      prefixIcon: const Icon(Icons.person_outline),
      suffixIcon: IconButton(
        tooltip: 'Choose saved farmer',
        onPressed: _chooseFarmer,
        icon: const Icon(Icons.arrow_drop_down_circle_outlined),
      ),
      border: const OutlineInputBorder(),
    );

    if (widget.isFormField) {
      return TextFormField(
        controller: widget.controller,
        textCapitalization: TextCapitalization.words,
        decoration: decoration,
        validator: widget.validator,
      );
    }
    return TextField(
      controller: widget.controller,
      textCapitalization: TextCapitalization.words,
      decoration: decoration,
    );
  }
}
