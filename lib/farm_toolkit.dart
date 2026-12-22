import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_language.dart';

class FarmToolkitPage extends StatefulWidget {
  const FarmToolkitPage({super.key});
  @override
  State<FarmToolkitPage> createState() => _FarmToolkitPageState();
}

class _FarmToolkitPageState extends State<FarmToolkitPage> {
  static const green = Color(0xFF176B3A);
  final area = TextEditingController(text: '1');
  final seedRate = TextEditingController(text: '20');
  final fertilizerRate = TextEditingController(text: '50');
  final waterDepth = TextEditingController(text: '25');
  final pumpFlow = TextEditingController(text: '10');
  final hours = TextEditingController(text: '2');
  final hourlyRate = TextEditingController(text: '800');
  final taskTitle = TextEditingController();
  List<Map<String, dynamic>> tasks = [];
  bool loading = true;
  double n(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;
  double get seedTotal => n(area) * n(seedRate);
  double get fertilizerTotal => n(area) * n(fertilizerRate);
  double get waterLitres => n(area) * 4046.856 * n(waterDepth) / 1000;
  double get pumpHours => n(pumpFlow) <= 0 ? 0 : waterLitres / (n(pumpFlow) * 60);
  double get machineCost => n(hours) * n(hourlyRate);

  @override
  void initState() { super.initState(); loadTasks(); }
  @override
  void dispose() {
    area.dispose(); seedRate.dispose(); fertilizerRate.dispose(); waterDepth.dispose();
    pumpFlow.dispose(); hours.dispose(); hourlyRate.dispose(); taskTitle.dispose(); super.dispose();
  }
  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final raw = jsonDecode(prefs.getString('farm_tasks') ?? '[]') as List;
      tasks = raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) { tasks = []; }
    if (mounted) setState(() => loading = false);
  }
  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('farm_tasks', jsonEncode(tasks));
  }
  Future<void> addTask() async {
    if (taskTitle.text.trim().isEmpty) return;
    final date = await showDatePicker(context: context, initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)));
    if (date == null || !mounted) return;
    setState(() { tasks.add({'title': taskTitle.text.trim(), 'date': date.toIso8601String(), 'done': false}); taskTitle.clear(); });
    await saveTasks();
  }
  Widget field(String label, TextEditingController c, String unit) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(controller: c, keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(labelText: label, suffixText: unit, border: const OutlineInputBorder(), isDense: true)));
  Widget result(String label, double value, String unit) => Container(
    margin: const EdgeInsets.only(top: 10), padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: const Color(0xFFE5F3E7), borderRadius: BorderRadius.circular(12)),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
      Text(value.toStringAsFixed(2) + ' ' + unit, style: const TextStyle(color: green, fontWeight: FontWeight.bold, fontSize: 16))
    ]));
  Widget panel(String title, IconData icon, List<Widget> inputs, Widget output, String note) => Card(
    color: Colors.white, elevation: 0, margin: const EdgeInsets.only(bottom: 12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: Colors.black12)),
    child: Padding(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, color: green), const SizedBox(width: 8), Expanded(child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)))]),
      const SizedBox(height: 13), ...inputs, output, const SizedBox(height: 7),
      Text(note, style: const TextStyle(color: Colors.black54, fontSize: 12))
    ])));
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Farm Toolkit')), backgroundColor: green, foregroundColor: Colors.white),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(15)),
          child: const Text('Planning calculators and a farm task list in one place.', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600))),
        const SizedBox(height: 14),
        panel('Seed requirement calculator', Icons.grass,
          [field('Farm area', area, 'acres'), field('Seed rate per acre', seedRate, 'kg/acre')],
          result('Estimated seed needed', seedTotal, 'kg'),
          'Use the seed rate recommended for your crop variety and local agriculture department.'),
        panel('Fertilizer quantity calculator', Icons.science_outlined,
          [field('Farm area', area, 'acres'), field('Recommended quantity per acre', fertilizerRate, 'kg/acre')],
          result('Estimated fertilizer quantity', fertilizerTotal, 'kg'),
          'This calculates your entered recommendation; follow soil-test and crop-specific advice.'),
        panel('Irrigation water estimator', Icons.water_drop_outlined,
          [field('Farm area', area, 'acres'), field('Water depth', waterDepth, 'mm'), field('Pump flow', pumpFlow, 'litres/min')],
          result('Estimated water volume', waterLitres, 'litres'),
          'Approximate full-field estimate. Pump runtime: ' + pumpHours.toStringAsFixed(2) + ' hours. Actual needs depend on soil, crop stage and rainfall.'),
        panel('Machinery rental estimator', Icons.agriculture,
          [field('Working hours', hours, 'hours'), field('Rental rate per hour', hourlyRate, '₹/hour')],
          result('Estimated rental cost', machineCost, '₹'),
          'Estimate only; add fuel, transport or operator charges separately if applicable.'),
        const SizedBox(height: 6),
        Text(tr('Farm task planner'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: TextField(controller: taskTitle, decoration: const InputDecoration(labelText: 'Task (e.g. spray, irrigate, harvest)', border: OutlineInputBorder()))),
          const SizedBox(width: 8),
          IconButton.filled(onPressed: addTask, style: IconButton.styleFrom(backgroundColor: green, foregroundColor: Colors.white), icon: const Icon(Icons.add))
        ]),
        const SizedBox(height: 10),
        if (loading) const Center(child: CircularProgressIndicator())
        else if (tasks.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No farm tasks yet. Add a task and choose its due date.')))
        else ...tasks.asMap().entries.map((entry) {
          final task = entry.value;
          final date = DateTime.tryParse(task['date']?.toString() ?? '');
          final done = task['done'] == true;
          final due = date == null ? '' : date.day.toString().padLeft(2, '0') + '/' + date.month.toString().padLeft(2, '0') + '/' + date.year.toString();
          final overdue = date != null && date.isBefore(DateTime.now().subtract(const Duration(days: 1))) && !done;
          return Card(child: CheckboxListTile(value: done, activeColor: green,
            onChanged: (value) async { setState(() => tasks[entry.key]['done'] = value ?? false); await saveTasks(); },
            title: Text(task['title']?.toString() ?? '', style: TextStyle(decoration: done ? TextDecoration.lineThrough : null)),
            subtitle: Text((overdue ? 'Overdue • ' : 'Due • ') + due),
            secondary: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async { setState(() => tasks.removeAt(entry.key)); await saveTasks(); })));
        }),
        const SizedBox(height: 10),
        const Text('Task dates are saved on this phone. Background push notifications are not enabled in this version.',
          style: TextStyle(color: Colors.black54, fontSize: 12))
      ])
    );
  }
}