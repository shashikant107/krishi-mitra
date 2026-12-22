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
    'Farm Toolkit':'ಕೃಷಿ ಉಪಕರಣಗಳ ಸಂಗ್ರಹ',
    'Farm task planner':'ಕೃಷಿ ಕಾರ್ಯ ಯೋಜಕ',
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
    'New ledger entry':'ಹೊಸ ಖಾತೆ ನಮೂದು',
    'Credit / Due':'ಸಾಲ / ಬಾಕಿ',
    'Payment received':'ಪಾವತಿ ಸ್ವೀಕರಿಸಲಾಗಿದೆ',
    'Enter a farmer name and a valid amount.':'ರೈತರ ಹೆಸರು ಮತ್ತು ಸರಿಯಾದ ಮೊತ್ತವನ್ನು ನಮೂದಿಸಿ.',
    'Save ledger entry':'ಖಾತೆ ನಮೂದನ್ನು ಉಳಿಸಿ',
    'Ledger entry saved.':'ಖಾತೆ ನಮೂದು ಉಳಿಸಲಾಗಿದೆ.',
    'Delete this entry?':'ಈ ನಮೂದನ್ನು ಅಳಿಸಬೇಕೇ?',
    'Delete entry':'ನಮೂದನ್ನು ಅಳಿಸಿ',
    'Add entry':'ನಮೂದು ಸೇರಿಸಿ',
    'Due amount after subtracting payments received':'ಸ್ವೀಕರಿಸಿದ ಪಾವತಿಗಳನ್ನು ಕಡಿತಗೊಳಿಸಿದ ನಂತರದ ಬಾಕಿ ಮೊತ್ತ',
    'Farmer transactions':'ರೈತರ ವಹಿವಾಟುಗಳು',
    'No ledger entries yet':'ಇನ್ನೂ ಖಾತೆ ನಮೂದುಗಳಿಲ್ಲ',
    'Add a due amount or record a payment received from a farmer.':'ಬಾಕಿ ಮೊತ್ತ ಸೇರಿಸಿ ಅಥವಾ ರೈತರಿಂದ ಪಡೆದ ಪಾವತಿಯನ್ನು ದಾಖಲಿಸಿ.',
    'Work / note (optional)':'ಕೆಲಸ / ಟಿಪ್ಪಣಿ (ಐಚ್ಛಿಕ)',
    'Amount (₹)':'ಮೊತ್ತ (₹)',
    'Add new crop':'ಹೊಸ ಬೆಳೆ ಸೇರಿಸಿ',
    'Sowing date':'ಬಿತ್ತನೆ ದಿನಾಂಕ',
    'Expected harvest date':'ನಿರೀಕ್ಷಿತ ಕೊಯ್ಲು ದಿನಾಂಕ',
    'Save crop':'ಬೆಳೆಯನ್ನು ಉಳಿಸಿ',
    'No crops added yet':'ಇನ್ನೂ ಬೆಳೆಗಳನ್ನು ಸೇರಿಸಿಲ್ಲ',
    'Add your first crop':'ನಿಮ್ಮ ಮೊದಲ ಬೆಳೆಯನ್ನು ಸೇರಿಸಿ',
    'Crop details':'ಬೆಳೆ ವಿವರಗಳು',
    'Estimated result':'ಅಂದಾಜು ಫಲಿತಾಂಶ',
    'Enter land measurement':'ಭೂಮಿಯ ಅಳತೆಯನ್ನು ನಮೂದಿಸಿ',
    'Converted land area':'ಪರಿವರ್ತಿಸಿದ ಭೂಮಿ ವಿಸ್ತೀರ್ಣ',
    'Land area':'ಭೂಮಿ ವಿಸ್ತೀರ್ಣ',
    'Input unit':'ಅಳತೆಯ ಘಟಕ',
    'Town or city':'ಪಟ್ಟಣ ಅಥವಾ ನಗರ',
    'Rain chance over the next 24 hours':'ಮುಂದಿನ 24 ಗಂಟೆಗಳ ಮಳೆಯ ಸಾಧ್ಯತೆ',
    'Find market prices':'ಮಾರುಕಟ್ಟೆ ಬೆಲೆಗಳನ್ನು ಹುಡುಕಿ',
    'Market results':'ಮಾರುಕಟ್ಟೆ ಫಲಿತಾಂಶಗಳು',
    'Rates per quintal':'ಪ್ರತಿ ಕ್ವಿಂಟಾಲ್ ದರಗಳು',
    'TOTAL TRACTOR WORK':'ಒಟ್ಟು ಟ್ರ್ಯಾಕ್ಟರ್ ಕೆಲಸ',
    'Save a tractor job in Tractor Calculator and it will appear here.':'ಟ್ರ್ಯಾಕ್ಟರ್ ಲೆಕ್ಕಾಚಾರದಲ್ಲಿ ಕೆಲಸವನ್ನು ಉಳಿಸಿದರೆ ಅದು ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತದೆ.',
    'Choose a farmer':'ರೈತರನ್ನು ಆಯ್ಕೆಮಾಡಿ',
    'Due after subtracting payments':'ಪಾವತಿಗಳನ್ನು ಕಡಿತಗೊಳಿಸಿದ ನಂತರದ ಬಾಕಿ',
    'No transactions recorded for this farmer yet.':'ಈ ರೈತರಿಗಾಗಿ ಇನ್ನೂ ಯಾವುದೇ ವಹಿವಾಟು ದಾಖಲಾಗಿಲ್ಲ.',
    'Backup & Restore':'ಬ್ಯಾಕಪ್ ಮತ್ತು ಮರುಸ್ಥಾಪನೆ',
    'Save backup file':'ಬ್ಯಾಕಪ್ ಫೈಲ್ ಉಳಿಸಿ',
    'Backup file created successfully.':'ಬ್ಯಾಕಪ್ ಫೈಲ್ ಯಶಸ್ವಿಯಾಗಿ ರಚಿಸಲಾಗಿದೆ.',
    'Backup failed':'ಬ್ಯಾಕಪ್ ವಿಫಲವಾಗಿದೆ',
    'Restore backup?':'ಬ್ಯಾಕಪ್ ಮರುಸ್ಥಾಪಿಸಬೇಕೇ?',
    'Restoring replaces the app data currently stored on this phone. Create a backup first if you want to keep the current data.':'ಮರುಸ್ಥಾಪಿಸುವುದರಿಂದ ಈ ಫೋನ್‌ನಲ್ಲಿರುವ ಪ್ರಸ್ತುತ ಅಪ್ಲಿಕೇಶನ್ ಡೇಟಾ ಬದಲಾಗುತ್ತದೆ. ಪ್ರಸ್ತುತ ಡೇಟಾವನ್ನು ಉಳಿಸಬೇಕಾದರೆ ಮೊದಲು ಬ್ಯಾಕಪ್ ರಚಿಸಿ.',
    'Continue':'ಮುಂದುವರಿಸಿ',
    'This is not a supported Krishi Mitra backup file.':'ಇದು ಬೆಂಬಲಿತ ಕೃಷಿ ಮಿತ್ರ ಬ್ಯಾಕಪ್ ಫೈಲ್ ಅಲ್ಲ.',
    'Backup restored successfully. Reopen the app to refresh all screens.':'ಬ್ಯಾಕಪ್ ಯಶಸ್ವಿಯಾಗಿ ಮರುಸ್ಥಾಪಿಸಲಾಗಿದೆ. ಎಲ್ಲಾ ಪರದೆಗಳನ್ನು ನವೀಕರಿಸಲು ಅಪ್ಲಿಕೇಶನ್ ಅನ್ನು ಮತ್ತೆ ತೆರೆಯಿರಿ.',
    'Restore failed':'ಮರುಸ್ಥಾಪನೆ ವಿಫಲವಾಗಿದೆ',
    'Keep your farming records safe':'ನಿಮ್ಮ ಕೃಷಿ ದಾಖಲೆಗಳನ್ನು ಸುರಕ್ಷಿತವಾಗಿಡಿ',
    'Save a backup file and keep it in a safe place. You can use it to restore your records on this or another phone.':'ಬ್ಯಾಕಪ್ ಫೈಲ್ ಉಳಿಸಿ ಸುರಕ್ಷಿತ ಸ್ಥಳದಲ್ಲಿ ಇಡಿ. ಇದೇ ಅಥವಾ ಬೇರೆ ಫೋನ್‌ನಲ್ಲಿ ನಿಮ್ಮ ದಾಖಲೆಗಳನ್ನು ಮರುಸ್ಥಾಪಿಸಲು ಇದನ್ನು ಬಳಸಬಹುದು.',
    'Create backup':'ಬ್ಯಾಕಪ್ ರಚಿಸಿ',
    'Export farmer profiles, tractor work, ledger, crops and app settings.':'ರೈತರ ವಿವರಗಳು, ಟ್ರ್ಯಾಕ್ಟರ್ ಕೆಲಸ, ಖಾತೆ, ಬೆಳೆಗಳು ಮತ್ತು ಅಪ್ಲಿಕೇಶನ್ ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ರಫ್ತು ಮಾಡಿ.',
    'Restore backup':'ಬ್ಯಾಕಪ್ ಮರುಸ್ಥಾಪಿಸಿ',
    'Import a Krishi Mitra JSON backup file.':'ಕೃಷಿ ಮಿತ್ರ JSON ಬ್ಯಾಕಪ್ ಫೈಲ್ ಆಮದು ಮಾಡಿ.',
    'Important: Restoring replaces current app records. Keep your backup file private because it may contain farmer names and phone numbers.':'ಮುಖ್ಯ: ಮರುಸ್ಥಾಪಿಸುವುದರಿಂದ ಪ್ರಸ್ತುತ ದಾಖಲೆಗಳು ಬದಲಾಗುತ್ತವೆ. ಬ್ಯಾಕಪ್‌ನಲ್ಲಿ ರೈತರ ಹೆಸರು ಮತ್ತು ಫೋನ್ ಸಂಖ್ಯೆ ಇರಬಹುದು; ಅದನ್ನು ಖಾಸಗಿಯಾಗಿ ಇಡಿ.',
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