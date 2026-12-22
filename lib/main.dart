import 'package:flutter/material.dart';

void main() {
  runApp(const KrishiMitraApp());
}

class KrishiMitraApp extends StatelessWidget {
  const KrishiMitraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Krishi Mitra',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F8F4),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B3A),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  final List<Map<String, dynamic>> tools = const [
    {'name': 'Tractor Calculator', 'icon': Icons.agriculture, 'color': Color(0xFFE5F3E7)},
    {'name': 'Land Calculator', 'icon': Icons.landscape, 'color': Color(0xFFE8EFFB)},
    {'name': 'Farmer Ledger', 'icon': Icons.people, 'color': Color(0xFFFFF0D9)},
    {'name': 'Crop Manager', 'icon': Icons.grass, 'color': Color(0xFFE5F3E7)},
    {'name': 'Crop Profit', 'icon': Icons.currency_rupee, 'color': Color(0xFFF1E8F8)},
    {'name': 'Work History', 'icon': Icons.history, 'color': Color(0xFFE8EFFB)},
    {'name': 'Weather', 'icon': Icons.cloud, 'color': Color(0xFFE6F2FA)},
    {'name': 'Market Prices', 'icon': Icons.store, 'color': Color(0xFFFFF0D9)},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF176B3A),
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(Icons.agriculture, size: 29),
            SizedBox(width: 10),
            Text('KRISHI MITRA',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined),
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
            const Text(
              'Your smart farming partner',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF176B3A),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('TODAY’S WEATHER',
                          style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.bold)),
                      Icon(Icons.wb_sunny,
                          color: Colors.orangeAccent, size: 35),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text('--°C',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 38,
                          fontWeight: FontWeight.bold)),
                  Text('Weather updates coming soon',
                      style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),

            const SizedBox(height: 25),
            const Text(
              'Farming Tools',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tools.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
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
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${tool['name']} will be built next!'),
                      ),
                    );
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
                          child: Icon(tool['icon'],
                              color: const Color(0xFF176B3A)),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          tool['name'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                'Made for Indian Farmers 🌱',
                style: TextStyle(color: Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
