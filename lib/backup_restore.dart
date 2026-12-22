import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_language.dart';

class BackupRestorePage extends StatefulWidget {
  const BackupRestorePage({super.key});

  @override
  State<BackupRestorePage> createState() => _BackupRestorePageState();
}

class _BackupRestorePageState extends State<BackupRestorePage> {
  bool _busy = false;

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  Future<void> _createBackup() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = <String, dynamic>{};
      for (final key in prefs.getKeys()) {
        final value = prefs.get(key);
        if (value is String || value is bool || value is int || value is double || value is List<String>) {
          data[key] = value;
        }
      }
      final backup = <String, dynamic>{
        'app': 'krishi_mitra_backup',
        'formatVersion': 1,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
        'data': data,
      };
      final bytes = Uint8List.fromList(utf8.encode(const JsonEncoder.withIndent('  ').convert(backup)));
      final date = DateTime.now();
      final filename = 'krishi_mitra_backup_${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}.json';
      final saved = await FilePicker.platform.saveFile(
        dialogTitle: tr('Save backup file'),
        fileName: filename,
        type: FileType.custom,
        allowedExtensions: ['json'],
        bytes: bytes,
      );
      if (saved != null) _message(tr('Backup file created successfully.'));
    } catch (error) {
      _message('${tr('Backup failed')}: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreBackup() async {
    if (_busy) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr('Restore backup?')),
        content: Text(tr('Restoring replaces the app data currently stored on this phone. Create a backup first if you want to keep the current data.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(tr('Cancel'))),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(tr('Continue'))),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _busy = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final bytes = result.files.single.bytes;
      if (bytes == null) throw const FormatException('The selected file could not be read.');
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map<String, dynamic> ||
          decoded['app'] != 'krishi_mitra_backup' ||
          decoded['formatVersion'] != 1 ||
          decoded['data'] is! Map) {
        throw const FormatException('This is not a supported Krishi Mitra backup file.');
      }
      final values = Map<String, dynamic>.from(decoded['data'] as Map);
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      for (final entry in values.entries) {
        final value = entry.value;
        if (value is String) {
          await prefs.setString(entry.key, value);
        } else if (value is bool) {
          await prefs.setBool(entry.key, value);
        } else if (value is int) {
          await prefs.setInt(entry.key, value);
        } else if (value is double) {
          await prefs.setDouble(entry.key, value);
        } else if (value is List) {
          await prefs.setStringList(entry.key, value.map((item) => item.toString()).toList());
        }
      }
      await loadAppLanguage();
      if (mounted) {
        setState(() {});
        _message(tr('Backup restored successfully. Reopen the app to refresh all screens.'));
      }
    } catch (error) {
      _message('${tr('Restore failed')}: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Backup & Restore')),
        backgroundColor: const Color(0xFF176B3A),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFE5F3E7),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.shield_outlined, size: 38, color: Color(0xFF176B3A)),
                const SizedBox(height: 10),
                Text(tr('Keep your farming records safe'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(tr('Save a backup file and keep it in a safe place. You can use it to restore your records on this or another phone.')),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Card(
            color: Colors.white,
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.backup_outlined)),
              title: Text(tr('Create backup'), style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(tr('Export farmer profiles, land records, tractor work, ledger, crops and app settings.')),
              trailing: const Icon(Icons.chevron_right),
              onTap: _busy ? null : _createBackup,
            ),
          ),
          Card(
            color: Colors.white,
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.settings_backup_restore)),
              title: Text(tr('Restore backup'), style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(tr('Import a Krishi Mitra JSON backup file.')),
              trailing: const Icon(Icons.chevron_right),
              onTap: _busy ? null : _restoreBackup,
            ),
          ),
          if (_busy) const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          ),
          const SizedBox(height: 12),
          Text(tr('Important: Restoring replaces current app records. Keep your backup file private because it may contain farmer names, phone numbers and land details.'), style: const TextStyle(color: Colors.black54, fontSize: 12)),
        ],
      ),
    );
  }
}
