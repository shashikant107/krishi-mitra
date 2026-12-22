import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

final ValueNotifier<String> appLanguage = ValueNotifier<String>('English');

Future<void> loadAppLanguage() async {
  final prefs = await SharedPreferences.getInstance();
  appLanguage.value = prefs.getString('app_language') ?? 'English';
}

Future<void> setAppLanguage(String language) async {
  appLanguage.value = language;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('app_language', language);
}

String tr(String english) {
  if (appLanguage.value != 'ಕನ್ನಡ') return english;
  const kannada = <String, String>{
    'KRISHI MITRA':'ಕೃಷಿ ಮಿತ್ರ',
    'Tractor Calculator':'ಟ್ರ್ಯಾಕ್ಟರ್ ಲೆಕ್ಕಾಚಾರ',
    'Land Calculator':'ಭೂಮಿ ಲೆಕ್ಕಾಚಾರ',
    'Farmer Ledger':'ರೈತರ ಖಾತೆ',
    'Crop Manager':'ಬೆಳೆ ನಿರ್ವಹಣೆ',
    'Crop Profit':'ಬೆಳೆ ಲಾಭ',
    'Work History':'ಕೆಲಸದ ಇತಿಹಾಸ',
    'Weather':'ಹವಾಮಾನ',
    'Market Prices':'ಮಾರುಕಟ್ಟೆ ಬೆಲೆಗಳು',
    'Farmer Profiles':'ರೈತರ ವಿವರಗಳು',
    'Farmer Reports':'ರೈತರ ವರದಿಗಳು',
    'Weather & Rain Alerts':'ಹವಾಮಾನ ಮತ್ತು ಮಳೆ ಎಚ್ಚರಿಕೆ',
    'Crop Profit Calculator':'ಬೆಳೆ ಲಾಭ ಲೆಕ್ಕಾಚಾರ',
    'Farmer-wise Reports':'ರೈತವಾರು ವರದಿಗಳು',
    'Your smart farming partner':'ನಿಮ್ಮ ಸ್ಮಾರ್ಟ್ ಕೃಷಿ ಸಹಾಯಕ',
    'Farming Tools':'ಕೃಷಿ ಉಪಕರಣಗಳು',
    'Made for Indian Farmers 🌱':'ಭಾರತೀಯ ರೈತರಿಗಾಗಿ 🌱',
    'TODAY’S WEATHER':'ಇಂದಿನ ಹವಾಮಾನ',
    'Weather updates coming soon':'ಹವಾಮಾನ ಮಾಹಿತಿ ಶೀಘ್ರದಲ್ಲೇ',
    'Select Language':'ಭಾಷೆ ಆಯ್ಕೆಮಾಡಿ',
    'English':'ಇಂಗ್ಲಿಷ್',
    'Kannada':'ಕನ್ನಡ',
    'New tractor work':'ಹೊಸ ಟ್ರ್ಯಾಕ್ಟರ್ ಕೆಲಸ',
    'Farmer name':'ರೈತರ ಹೆಸರು',
    'Working hours':'ಕೆಲಸದ ಗಂಟೆಗಳು',
    'Rate per hour (₹)':'ಪ್ರತಿ ಗಂಟೆಯ ದರ (₹)',
    'TOTAL AMOUNT':'ಒಟ್ಟು ಮೊತ್ತ',
    'Save work record':'ಕೆಲಸದ ವಿವರ ಉಳಿಸಿ',
    'Saved work history':'ಉಳಿಸಿದ ಕೆಲಸದ ಇತಿಹಾಸ',
    'records':'ದಾಖಲೆಗಳು',
    'No work records yet. Add your first tractor work above.':'ಇನ್ನೂ ಕೆಲಸದ ದಾಖಲೆಗಳಿಲ್ಲ. ಮೇಲಿನಿಂದ ಮೊದಲ ಕೆಲಸವನ್ನು ಸೇರಿಸಿ.',
    'Search farmer name':'ರೈತರ ಹೆಸರನ್ನು ಹುಡುಕಿ',
    'Saved jobs':'ಉಳಿಸಿದ ಕೆಲಸಗಳು',
    'No work history yet':'ಇನ್ನೂ ಕೆಲಸದ ಇತಿಹಾಸವಿಲ್ಲ',
    'No farmer found.':'ಯಾವ ರೈತರೂ ಕಂಡುಬಂದಿಲ್ಲ.',
    'Delete':'ಅಳಿಸಿ',
    'Cancel':'ರದ್ದುಮಾಡಿ',
    'Save':'ಉಳಿಸಿ',
    'Refresh':'ಮತ್ತೆ ಲೋಡ್ ಮಾಡಿ',
    'Add farmer':'ರೈತರನ್ನು ಸೇರಿಸಿ',
    'Add crop':'ಬೆಳೆ ಸೇರಿಸಿ',
    'Select farmer':'ರೈತರನ್ನು ಆಯ್ಕೆಮಾಡಿ',
    'Monthly report':'ಮಾಸಿಕ ವರದಿ',
    'OUTSTANDING BALANCE':'ಬಾಕಿ ಮೊತ್ತ',
    'Total dues recorded':'ಒಟ್ಟು ಬಾಕಿ ದಾಖಲಾತಿ',
    'Payments received':'ಸ್ವೀಕರಿಸಿದ ಪಾವತಿಗಳು',
    'Tractor work charges':'ಟ್ರ್ಯಾಕ್ಟರ್ ಕೆಲಸದ ಶುಲ್ಕ',
    'Minimum':'ಕನಿಷ್ಠ',
    'Modal':'ಮಧ್ಯಮ',
    'Maximum':'ಗರಿಷ್ಠ',
    'Search':'ಹುಡುಕಿ',
    'No results found':'ಯಾವುದೇ ಫಲಿತಾಂಶಗಳಿಲ್ಲ',
  };
  return kannada[english] ?? english;
}

Future<void> showLanguagePicker(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(tr('Select Language'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          ListTile(
            leading: const Text('🇬🇧', style: TextStyle(fontSize: 24)),
            title: const Text('English'),
            trailing: appLanguage.value == 'English' ? const Icon(Icons.check_circle, color: Colors.green) : null,
            onTap: () async { await setAppLanguage('English'); if (sheetContext.mounted) Navigator.pop(sheetContext); },
          ),
          ListTile(
            leading: const Text('🇮🇳', style: TextStyle(fontSize: 24)),
            title: const Text('ಕನ್ನಡ'),
            trailing: appLanguage.value == 'ಕನ್ನಡ' ? const Icon(Icons.check_circle, color: Colors.green) : null,
            onTap: () async { await setAppLanguage('ಕನ್ನಡ'); if (sheetContext.mounted) Navigator.pop(sheetContext); },
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}