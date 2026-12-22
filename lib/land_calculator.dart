import 'package:flutter/material.dart';
import 'app_language.dart';

class LandCalculatorPage extends StatefulWidget {
  const LandCalculatorPage({super.key});

  @override
  State<LandCalculatorPage> createState() => _LandCalculatorPageState();
}

class _LandCalculatorPageState extends State<LandCalculatorPage> {
  final _valueController = TextEditingController(text: '1');
  String _unit = 'Acres';

  static const _units = ['Acres', 'Guntas', 'Square feet', 'Hectares'];

  double get _squareFeet {
    final value = double.tryParse(_valueController.text.trim()) ?? 0;
    switch (_unit) {
      case 'Guntas':
        return value * 1089;
      case 'Square feet':
        return value;
      case 'Hectares':
        return value * 107639.104167;
      default:
        return value * 43560;
    }
  }

  String _format(double value) {
    if (!value.isFinite) return '0';
    return value.toStringAsFixed(4).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sqft = _squareFeet;
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Land Calculator')),
        backgroundColor: const Color(0xFF176B3A),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFE5F3E7),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              children: [
                Icon(Icons.landscape, size: 42, color: Color(0xFF176B3A)),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Convert land measurements quickly. Useful for acres, guntas, square feet and hectares.',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Card(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Colors.black12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Enter land measurement', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _valueController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Land area',
                      hintText: 'Enter a number',
                      prefixIcon: Icon(Icons.edit_location_alt_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _unit,
                    decoration: const InputDecoration(
                      labelText: 'Input unit',
                      prefixIcon: Icon(Icons.straighten),
                      border: OutlineInputBorder(),
                    ),
                    items: _units.map((unit) => DropdownMenuItem(value: unit, child: Text(unit))).toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _unit = value);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text('Converted land area', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _resultCard('Acres', _format(sqft / 43560), Icons.landscape),
          _resultCard('Guntas', _format(sqft / 1089), Icons.grid_view),
          _resultCard('Square feet', _format(sqft), Icons.square_foot),
          _resultCard('Hectares', _format(sqft / 107639.104167), Icons.public),
          const SizedBox(height: 12),
          const Text(
            'Standard conversion: 1 acre = 40 guntas = 43,560 sq ft. Local land records may use different customary units.',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _resultCard(String label, String value, IconData icon) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Colors.black12),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE5F3E7),
          child: Icon(icon, color: const Color(0xFF176B3A)),
        ),
        title: Text(label),
        trailing: Text(
          value,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF176B3A)),
        ),
      ),
    );
  }
}
