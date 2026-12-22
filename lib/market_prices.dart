import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MarketPricesPage extends StatefulWidget {
  const MarketPricesPage({super.key});

  @override
  State<MarketPricesPage> createState() => _MarketPricesPageState();
}

class _MarketPricesPageState extends State<MarketPricesPage> {
  static const _green = Color(0xFF176B3A);
  static const _states = [
    'Karnataka', 'Andhra Pradesh', 'Tamil Nadu', 'Telangana',
    'Maharashtra', 'Kerala', 'Goa',
  ];
  static const _commodities = [
    'Tomato', 'Onion', 'Potato', 'Maize', 'Ragi',
    'Paddy(Dhan)(Common)', 'Wheat', 'Turmeric', 'Cotton', 'Arecanut',
  ];

  String _state = 'Karnataka';
  String _commodity = 'Tomato';
  final _districtController = TextEditingController();
  List<Map<String, dynamic>> _records = [];
  bool _loading = false;
  String? _error;
  DateTime? _lastUpdated;

  @override
  void initState() {
    super.initState();
    _loadPrices();
  }

  @override
  void dispose() {
    _districtController.dispose();
    super.dispose();
  }

  Future<void> _loadPrices() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final query = <String, String>{
        'state': _state,
        'commodity': _commodity,
        'limit': '1000',
      };
      final uri = Uri.https('api.dharun.dev', '/v1/mandi', query);
      final response = await http.get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw Exception('Market price service is unavailable. Please try again.');
      }
      final decoded = jsonDecode(response.body);
      final dynamic raw = decoded is Map ? decoded['data'] ?? decoded['records'] : decoded;
      final List<dynamic> rows = raw is List ? raw : [];
      var parsed = rows
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
      final district = _districtController.text.trim().toLowerCase();
      if (district.isNotEmpty) {
        parsed = parsed.where((row) =>
          (row['district']?.toString() ?? '').toLowerCase().contains(district)
        ).toList();
      }
      if (!mounted) return;
      setState(() {
        _records = parsed;
        _lastUpdated = DateTime.now();
        _loading = false;
        if (parsed.isEmpty) {
          _error = 'No price records found for this selection. Try another crop or leave the district blank.';
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  String _value(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value == null || value.toString().trim().isEmpty) return '—';
    return value.toString();
  }

  String _price(Map<String, dynamic> row, String key) {
    final value = num.tryParse(row[key]?.toString() ?? '');
    if (value == null) return '—';
    return '₹${value.toStringAsFixed(0)}';
  }

  String get _updatedText {
    final time = _lastUpdated;
    if (time == null) return '';
    return 'Fetched ${time.day.toString().padLeft(2, '0')}/${time.month.toString().padLeft(2, '0')}/${time.year} at ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Market Prices'),
        backgroundColor: _green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Refresh prices',
            onPressed: _loading ? null : _loadPrices,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE5F3E7),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(Icons.storefront, color: _green, size: 34),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Check wholesale mandi prices reported by agricultural markets.',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _state,
            decoration: const InputDecoration(
              labelText: 'State',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.map_outlined),
            ),
            items: _states.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: _loading ? null : (value) {
              if (value != null) setState(() => _state = value);
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _commodity,
            decoration: const InputDecoration(
              labelText: 'Crop / Commodity',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.grass),
            ),
            items: _commodities.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: _loading ? null : (value) {
              if (value != null) setState(() => _commodity = value);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _districtController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'District (optional)',
              hintText: 'e.g. Bengaluru Rural',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.location_city),
            ),
            onSubmitted: (_) => _loadPrices(),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _loading ? null : _loadPrices,
            icon: const Icon(Icons.search),
            label: const Text('Find market prices'),
            style: FilledButton.styleFrom(
              backgroundColor: _green,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 18),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            ),
          if (_error != null)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(_error!, style: const TextStyle(color: Colors.brown)),
            ),
          if (_records.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Market results', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                Text('${_records.length} found', style: const TextStyle(color: Colors.black54)),
              ],
            ),
            const SizedBox(height: 4),
            Text(_updatedText, style: const TextStyle(color: Colors.black54, fontSize: 12)),
            const SizedBox(height: 10),
            ..._records.map((row) => _priceCard(row)),
          ],
          const SizedBox(height: 12),
          const Text(
            'Prices are wholesale rates in rupees per quintal (100 kg), as reported by markets. '
            'The reporting date may be older than today. Check the date on each result before selling. '
            'Source: Agmarknet data via data.gov.in, accessed through India API.',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _priceCard(Map<String, dynamic> row) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Colors.black12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_value(row, 'commodity')} • ${_value(row, 'variety')}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '${_value(row, 'market')}, ${_value(row, 'district')}',
              style: const TextStyle(color: Colors.black54),
            ),
            Text(
              '${_value(row, 'state')} • Date: ${_value(row, 'arrival_date')}',
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
            const Divider(height: 20),
            Row(
              children: [
                _priceColumn('Minimum', _price(row, 'min_price')),
                _priceColumn('Modal', _price(row, 'modal_price'), highlight: true),
                _priceColumn('Maximum', _price(row, 'max_price')),
              ],
            ),
            const SizedBox(height: 8),
            const Text('Rates per quintal', style: TextStyle(color: Colors.black45, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _priceColumn(String label, String value, {bool highlight = false}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54, fontSize: 12)),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: highlight ? _green : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
