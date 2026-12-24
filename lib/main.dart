import 'dart:convert';

import 'package:flutter/material.dart';
import 'ads_banner.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_gate.dart';
import 'farmer_ledger.dart';
import 'land_calculator.dart';
import 'crop_manager.dart';
import 'crop_profit.dart';
import 'weather_page.dart';
import 'market_prices.dart';
import 'work_history.dart';
import 'farmer_profiles.dart';
import 'farmer_name_input.dart';
import 'farmer_reports.dart';
import 'app_language.dart';
import 'backup_restore.dart';
import 'farm_toolkit.dart';
import 'crop_guidance.dart';
import 'farmer_land_records.dart';
import 'reminders_page.dart';
import 'government_services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KrushiMitraStartup());
}

/// Shows a visible startup screen instead of closing if initialization fails.
class KrushiMitraStartup extends StatefulWidget {
  const KrushiMitraStartup({super.key});

  @override
  State<KrushiMitraStartup> createState() => _KrushiMitraStartupState();
}

class _KrushiMitraStartupState extends State<KrushiMitraStartup> {
  Object? _startupError;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _startupError = null;
      });
    }

    try {
      // Ads are optional. A Google Mobile Ads initialization problem must
      // never prevent farmers from opening the app.
      try {
        await MobileAds.instance.initialize();
      } catch (error) {
        debugPrint('AdMob initialization failed: $error');
      }

      await Supabase.initialize(
        url: 'https://iytpkmugxngbjrwxxbxu.supabase.co',
        anonKey: 'sb_publishable_WkaSq-VgGYEdfNXW_HxI1g_3DzkOUCe',
      );

      // Keep the default language if saved-language loading fails.
      try {
        await loadAppLanguage();
      } catch (error) {
        debugPrint('Language loading failed: $error');
      }

      if (mounted) {
        setState(() {
          _loading = false;
          _startupError = null;
        });
      }
    } catch (error, stackTrace) {
      debugPrint('Krushi Mitra startup failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (mounted) {
        setState(() {
          _loading = false;
          _startupError = error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loading && _startupError == null) {
      return const KrishiMitraApp();
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Krushi Mitra',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B3A)),
      ),
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _loading
                ? const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.agriculture, size: 56, color: Color(0xFF176B3A)),
                      SizedBox(height: 16),
                      Text('Krushi Mitra', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      SizedBox(height: 12),
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Starting app…'),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 52, color: Colors.red),
                      const SizedBox(height: 12),
                      const Text('Krushi Mitra could not start',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text(
                        'Please check your internet connection and try again. Your saved data has not been cleared.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        _startupError.toString(),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _initializeApp,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class KrishiMitraApp extends StatelessWidget {
  final bool testMode;
  const KrishiMitraApp({super.key, this.testMode = false});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: appLanguage,
      builder: (context, language, child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Krishi Mitra',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F8F4),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B3A)),
      ),
      home: testMode ? const HomeScreen() : const AuthGate(home: HomeScreen()),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<Map<String, dynamic>> tools = [
    {'name': 'Tractor Calculator', 'icon': Icons.agriculture, 'color': Color(0xFFE5F3E7)},
    {'name': 'Land Calculator', 'icon': Icons.landscape, 'color': Color(0xFFE8EFFB)},
    {'name': 'Farmer Ledger', 'icon': Icons.people, 'color': Color(0xFFFFF0D9)},
    {'name': 'Crop Manager', 'icon': Icons.grass, 'color': Color(0xFFE5F3E7)},
    {'name': 'Crop Profit', 'icon': Icons.currency_rupee, 'color': Color(0xFFF1E8F8)},
    {'name': 'Work History', 'icon': Icons.history, 'color': Color(0xFFE8EFFB)},
    {'name': 'Weather', 'icon': Icons.cloud, 'color': Color(0xFFE6F2FA)},
    {'name': 'Market Prices', 'icon': Icons.store, 'color': Color(0xFFFFF0D9)},
    {'name': 'Farmer Profiles', 'icon': Icons.person_search, 'color': Color(0xFFE5F3E7)},
    {'name': 'Farmer Reports', 'icon': Icons.assessment, 'color': Color(0xFFE8EFFB)},
    {'name': 'Farm Toolkit', 'icon': Icons.calculate_outlined, 'color': Color(0xFFE5F3E7)},
    {'name': 'Crop Guidance', 'icon': Icons.eco_outlined, 'color': Color(0xFFE5F3E7)},
    {'name': 'Farmer Land Records', 'icon': Icons.map_outlined, 'color': Color(0xFFE8EFFB)},
    {'name': 'Reminders & Notifications', 'icon': Icons.notifications_active_outlined, 'color': Color(0xFFFFF0D9)},
    {'name': 'Government Schemes & Services', 'icon': Icons.account_balance_outlined, 'color': Color(0xFFE5F3E7)},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF176B3A),
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Icon(Icons.agriculture, size: 29),
            SizedBox(width: 10),
            Text(tr('KRISHI MITRA'), style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: tr('Select Language'),
            onPressed: () => showLanguagePicker(context),
            icon: const Icon(Icons.language),
          ),
          IconButton(
            tooltip: tr('Backup & Restore'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const BackupRestorePage()),
            ),
            icon: const Icon(Icons.backup_outlined),
          ),
          IconButton(
            tooltip: tr('Reminders'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const RemindersPage()),
            ),
            icon: const Icon(Icons.notifications_outlined),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async => Supabase.instance.client.auth.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ನಮಸ್ಕಾರ, ರೈತರೇ! 👋',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(tr('Your smart farming partner'), style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF176B3A),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(tr('TODAY’S WEATHER'), style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                      Icon(Icons.wb_sunny, color: Colors.orangeAccent, size: 35),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(tr('Open full forecast'), style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
                  Text(tr('Search your city for weather and rain alerts'), style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 25),
            Text(tr('Farming Tools'), style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tools.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.25,
              ),
              itemBuilder: (context, index) {
                final tool = tools[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    if (tool['name'] == 'Tractor Calculator') {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const TractorCalculatorPage()),
                      );
                    } else if (tool['name'] == 'Farmer Ledger') {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const FarmerLedgerPage()),
                      );
                    } else if (tool['name'] == 'Land Calculator') {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const LandCalculatorPage()),
                      );
                    } else if (tool['name'] == 'Crop Manager') {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const CropManagerPage()),
                      );
                    } else if (tool['name'] == 'Crop Profit') {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const CropProfitPage()),
                      );
                    } else if (tool['name'] == 'Weather') {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const WeatherPage()),
                      );
                    } else if (tool['name'] == 'Market Prices') {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const MarketPricesPage()),
                      );
                    } else if (tool['name'] == 'Work History') {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const WorkHistoryPage()),
                      );
                    } else if (tool['name'] == 'Farmer Profiles') {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const FarmerProfilesPage()),
                      );
                    } else if (tool['name'] == 'Farmer Reports') {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const FarmerReportsPage()),
                      );
                    } else if (tool['name'] == 'Crop Guidance') {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const CropGuidancePage()),
                      );
                    } else if (tool['name'] == 'Farmer Land Records') {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const FarmerLandRecordsPage()),
                      );
                    } else if (tool['name'] == 'Farm Toolkit') {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const FarmToolkitPage()),
                      );
                    } else if (tool['name'] == 'Reminders & Notifications') {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const RemindersPage()),
                      );
                    } else if (tool['name'] == 'Government Schemes & Services') {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const GovernmentServicesPage()),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${tool['name']} will be built in a future update.')),
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          backgroundColor: tool['color'],
                          child: Icon(tool['icon'], color: const Color(0xFF176B3A)),
                        ),
                        const SizedBox(height: 12),
                        Text(tr(tool['name'] as String), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            const Center(child: KrushiMitraBannerAd()),
            const SizedBox(height: 12),
            Center(
              child: Text(tr('Made for Indian Farmers 🌱'), style: const TextStyle(color: Colors.black54)),
            ),
          ],
        ),
      ),
    );
  }
}

class TractorCalculatorPage extends StatefulWidget {
  const TractorCalculatorPage({super.key});

  @override
  State<TractorCalculatorPage> createState() => _TractorCalculatorPageState();
}

class _TractorCalculatorPageState extends State<TractorCalculatorPage> {
  final _formKey = GlobalKey<FormState>();
  final _farmerController = TextEditingController();
  final _hoursController = TextEditingController();
  final _rateController = TextEditingController();
  List<Map<String, dynamic>> _records = [];
  bool _loading = true;

  double get _total {
    final hours = double.tryParse(_hoursController.text) ?? 0;
    final rate = double.tryParse(_rateController.text) ?? 0;
    return hours * rate;
  }

  @override
  void initState() {
    super.initState();
    _loadRecords();
    _hoursController.addListener(_refreshTotal);
    _rateController.addListener(_refreshTotal);
  }

  void _refreshTotal() {
    if (mounted) setState(() {});
  }

  Future<void> _loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('tractor_work_records') ?? '[]';
    final decoded = jsonDecode(saved) as List<dynamic>;
    if (!mounted) return;
    setState(() {
      _records = decoded.map((item) => Map<String, dynamic>.from(item as Map)).toList().reversed.toList();
      _loading = false;
    });
  }

  Future<void> _saveRecord() async {
    if (!_formKey.currentState!.validate()) return;
    final hours = double.parse(_hoursController.text.trim());
    final rate = double.parse(_rateController.text.trim());
    final record = <String, dynamic>{
      'farmer': _farmerController.text.trim(),
      'hours': hours,
      'rate': rate,
      'total': hours * rate,
      'date': DateTime.now().toIso8601String(),
    };
    final prefs = await SharedPreferences.getInstance();
    final allRecords = [..._records.reversed, record];
    await prefs.setString('tractor_work_records', jsonEncode(allRecords));
    if (!mounted) return;
    setState(() => _records.insert(0, record));
    _farmerController.clear();
    _hoursController.clear();
    _rateController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tractor work saved successfully!')),
    );
  }

  @override
  void dispose() {
    _farmerController.dispose();
    _hoursController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  String _money(dynamic value) => '₹${(value as num).toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Tractor Calculator')),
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
                Icon(Icons.agriculture, size: 42, color: Color(0xFF176B3A)),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Calculate tractor work charges and save each farmer’s record.',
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
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('New tractor work', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 14),
                    FarmerNameInput(
                      controller: _farmerController,
                      labelText: 'Farmer name',
                      isFormField: true,
                      validator: (value) => value == null || value.trim().isEmpty ? 'Enter farmer name' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _hoursController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Working hours',
                        hintText: 'e.g. 2.5',
                        prefixIcon: Icon(Icons.schedule),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final number = double.tryParse(value?.trim() ?? '');
                        return number == null || number <= 0 ? 'Enter valid hours' : null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _rateController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Rate per hour (₹)',
                        prefixIcon: Icon(Icons.currency_rupee),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final number = double.tryParse(value?.trim() ?? '');
                        return number == null || number <= 0 ? 'Enter a valid hourly rate' : null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF176B3A),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          const Text('TOTAL AMOUNT', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 5),
                          Text(_money(_total), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _saveRecord,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Save work record'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF176B3A),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Saved work history', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              Text('${_records.length} records', style: const TextStyle(color: Colors.black54)),
            ],
          ),
          const SizedBox(height: 10),
          if (_loading)
            const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
          else if (_records.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: const Center(child: Text('No work records yet. Add your first tractor work above.')),
            )
          else
            ..._records.map((record) {
              final date = DateTime.tryParse(record['date']?.toString() ?? '');
              final dateText = date == null
                  ? ''
                  : '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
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
                  subtitle: Text('${record['hours']} hours × ${_money(record['rate'])} / hour  •  $dateText'),
                  trailing: Text(_money(record['total']), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF176B3A))),
                ),
              );
            }),
        ],
      ),
    );
  }
}
