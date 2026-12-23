import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'app_language.dart';

class GovernmentServicesPage extends StatelessWidget {
  const GovernmentServicesPage({super.key});

  static const Color _green = Color(0xFF176B3A);

  static const List<Map<String, String>> _services = [
    {
      'title': 'PM-KISAN Samman Nidhi',
      'description': 'Farmer registration, eKYC, beneficiary status and payment information.',
      'url': 'https://pmkisan.gov.in/',
      'icon': 'support'
    },
    {
      'title': 'Crop insurance - PMFBY',
      'description': 'Explore crop insurance, enrolment, premium calculator, application status and loss reporting.',
      'url': 'https://pmfby.gov.in/',
      'icon': 'insurance'
    },
    {
      'title': 'Karnataka FRUITS registration',
      'description': 'Karnataka farmer ID and unified beneficiary registration services.',
      'url': 'https://fruitspmk.karnataka.gov.in/',
      'icon': 'registration'
    },
    {
      'title': 'Karnataka Raitha Mitra',
      'description': 'Karnataka Agriculture Department schemes, guidelines and online services.',
      'url': 'https://raitamitra.karnataka.gov.in/',
      'icon': 'state'
    },
    {
      'title': 'Samrakshane crop insurance status',
      'description': 'Check crop insurance application information for Karnataka.',
      'url': 'https://samrakshane.karnataka.gov.in/',
      'icon': 'status'
    },
    {
      'title': 'Kisan Credit Card (KCC)',
      'description': 'Learn about KCC crop loans and ask your bank about current eligibility and terms.',
      'url': 'https://pmkisan.gov.in/',
      'icon': 'credit'
    },
    {
      'title': 'PM Formalisation of Micro Food Processing',
      'description': 'Information and application portal for eligible micro food-processing units.',
      'url': 'https://pmfme.mofpi.gov.in/',
      'icon': 'business'
    },
  ];

  Future<void> _openPortal(BuildContext context, String address) async {
    final uri = Uri.parse(address);
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open website. Please try again.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open website. Please try again.')),
        );
      }
    }
  }

  IconData _icon(String key) {
    switch (key) {
      case 'support': return Icons.currency_rupee;
      case 'insurance': return Icons.shield_outlined;
      case 'registration': return Icons.assignment_ind_outlined;
      case 'state': return Icons.agriculture;
      case 'status': return Icons.fact_check_outlined;
      case 'credit': return Icons.account_balance_wallet_outlined;
      default: return Icons.storefront_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Government Schemes & Services')),
        backgroundColor: _green,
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
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.account_balance_outlined, color: _green, size: 38),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    tr('Official schemes and farmer services'),
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(tr('Government Schemes & Services'),
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._services.map((service) => Card(
                color: Colors.white,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Colors.black12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFFE5F3E7),
                        child: Icon(_icon(service['icon']!), color: _green),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tr(service['title']!),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            const SizedBox(height: 5),
                            Text(tr(service['description']!),
                                style: const TextStyle(height: 1.35, color: Colors.black87)),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () => _openPortal(context, service['url']!),
                              icon: const Icon(Icons.open_in_new, size: 17),
                              label: Text(tr('Open official website')),
                              style: OutlinedButton.styleFrom(foregroundColor: _green),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 10),
          Card(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: Colors.black12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Documents checklist'),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Text(tr('Keep these documents ready'),
                      style: const TextStyle(color: Colors.black54)),
                  const SizedBox(height: 12),
                  for (final item in [
                    'Aadhaar card',
                    'Land record / RTC',
                    'Bank passbook',
                    'Registered mobile number',
                    'Passport-size photo',
                    'Crop and sowing details',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline, color: _green, size: 20),
                          const SizedBox(width: 9),
                          Expanded(child: Text(tr(item))),
                        ],
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(tr('Documents vary by scheme and application. Check the official portal before applying.'),
                      style: const TextStyle(fontSize: 12, color: Colors.black54, height: 1.4)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4DF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: Colors.brown),
                const SizedBox(width: 9),
                Expanded(child: Text(tr('Krushi Mitra is an information guide, not a government office. Scheme rules, eligibility, dates and benefits can change. Confirm everything on the official portal or at your local agriculture office. Never share OTP, PIN or bank passwords.'),
                    style: const TextStyle(fontSize: 12, height: 1.4))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
