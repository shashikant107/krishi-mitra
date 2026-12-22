import 'package:flutter/material.dart';
import 'app_language.dart';

class CropProfitPage extends StatefulWidget {
  const CropProfitPage({super.key});

  @override
  State<CropProfitPage> createState() => _CropProfitPageState();
}

class _CropProfitPageState extends State<CropProfitPage> {
  final _areaController = TextEditingController(text: '1');
  final _yieldController = TextEditingController();
  final _priceController = TextEditingController();
  final _expenseController = TextEditingController();

  double _number(TextEditingController controller) =>
      double.tryParse(controller.text.trim()) ?? 0;

  double get _area => _number(_areaController);
  double get _yield => _number(_yieldController);
  double get _price => _number(_priceController);
  double get _expenses => _number(_expenseController);
  double get _revenue => _area * _yield * _price;
  double get _profit => _revenue - _expenses;

  @override
  void initState() {
    super.initState();
    for (final controller in [
      _areaController, _yieldController, _priceController, _expenseController,
    ]) {
      controller.addListener(_refresh);
    }
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _areaController.dispose();
    _yieldController.dispose();
    _priceController.dispose();
    _expenseController.dispose();
    super.dispose();
  }

  String _money(double value) => '₹${value.toStringAsFixed(2)}';

  Widget _numberField({
    required String label,
    required TextEditingController controller,
    required String suffix,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isProfit = _profit >= 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Crop Profit Calculator')),
        backgroundColor: const Color(0xFF176B3A),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: const Color(0xFFE5F3E7),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Estimate your crop income and profit before harvest. Enter your expected yield, selling price and total expenses.',
              style: TextStyle(fontSize: 15),
            ),
          ),
          const SizedBox(height: 18),
          Card(
            color: Colors.white,
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Crop details', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  _numberField(label: 'Cultivated area', controller: _areaController, suffix: 'acres'),
                  _numberField(label: 'Expected yield per acre', controller: _yieldController, suffix: 'kg'),
                  _numberField(label: 'Expected selling price', controller: _priceController, suffix: '₹ / kg'),
                  _numberField(label: 'Total farming expenses', controller: _expenseController, suffix: '₹'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Card(
            color: Colors.white,
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Estimated result', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _resultRow('Expected income', _money(_revenue)),
                  const Divider(height: 22),
                  _resultRow('Total expenses', _money(_expenses)),
                  const Divider(height: 22),
                  Text(isProfit ? 'ESTIMATED PROFIT' : 'ESTIMATED LOSS',
                      style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Text(
                    _money(_profit.abs()),
                    key: const Key('crop_profit_result'),
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: isProfit ? const Color(0xFF176B3A) : Colors.red,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Per acre: ${_money(_area > 0 ? _profit / _area : 0)}',
                      style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'This is an estimate. Actual yield, market price and expenses may change.',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.black87)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
