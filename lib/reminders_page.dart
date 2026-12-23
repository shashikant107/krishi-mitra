import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'app_language.dart';

class ReminderNotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    }
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  static Future<bool> requestPermission() async {
    await initialize();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission();
    return granted ?? true;
  }

  static Future<void> schedule({
    required int id,
    required String title,
    required String category,
    required DateTime dateTime,
  }) async {
    await initialize();
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: '$category reminder • Krushi Mitra',
      scheduledDate: tz.TZDateTime.from(dateTime, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'farm_reminders',
          'Farm reminders',
          channelDescription: 'Alerts for farm activities and important tasks.',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  static Future<void> cancel(int id) async {
    await initialize();
    await _plugin.cancel(id: id);
  }
}

class RemindersPage extends StatefulWidget {
  const RemindersPage({super.key});

  @override
  State<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends State<RemindersPage> {
  static const green = Color(0xFF176B3A);
  static const storageKey = 'farm_reminders';
  List<Map<String, dynamic>> reminders = [];
  bool loading = true;
  bool notificationsEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final raw = jsonDecode(prefs.getString(storageKey) ?? '[]') as List;
      reminders = raw.map((item) => Map<String, dynamic>.from(item as Map)).toList();
    } catch (_) {
      reminders = [];
    }
    notificationsEnabled = prefs.getBool('farm_notifications_enabled') ?? false;
    reminders.sort((a, b) => (DateTime.tryParse(a['dateTime']?.toString() ?? '') ??
        DateTime(2100)).compareTo(DateTime.tryParse(b['dateTime']?.toString() ?? '') ??
        DateTime(2100)));
    if (mounted) setState(() => loading = false);
    if (notificationsEnabled) {
      for (final item in reminders) {
        final date = DateTime.tryParse(item['dateTime']?.toString() ?? '');
        if (item['done'] != true && date != null && date.isAfter(DateTime.now())) {
          try {
            await ReminderNotificationService.schedule(
              id: item['notificationId'] as int,
              title: item['title'].toString(),
              category: item['category'].toString(),
              dateTime: date,
            );
          } catch (_) {}
        }
      }
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode(reminders));
  }

  Future<void> _enableNotifications() async {
    try {
      final granted = await ReminderNotificationService.requestPermission();
      if (!mounted) return;
      setState(() => notificationsEnabled = granted);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('farm_notifications_enabled', granted);
      if (granted) {
        for (final item in reminders) {
          final date = DateTime.tryParse(item['dateTime']?.toString() ?? '');
          if (item['done'] != true && date != null && date.isAfter(DateTime.now())) {
            await ReminderNotificationService.schedule(
              id: item['notificationId'] as int,
              title: item['title'].toString(),
              category: item['category'].toString(),
              dateTime: date,
            );
          }
        }
        _message(tr('Notifications are enabled on this phone.'));
      } else {
        _message(tr('Permission not granted. You can enable it in phone settings.'));
      }
    } catch (_) {
      _message(tr('Could not schedule notification.'));
    }
  }

  void _message(String value) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  Future<void> _addReminder() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => const _ReminderDialog(),
    );
    if (result == null) return;
    final dateTime = result['dateTime'] as DateTime;
    final id = DateTime.now().microsecondsSinceEpoch.remainder(2000000000);
    final reminder = <String, dynamic>{
      'notificationId': id,
      'title': result['title'],
      'category': result['category'],
      'dateTime': dateTime.toIso8601String(),
      'done': false,
    };
    setState(() {
      reminders.add(reminder);
      reminders.sort((a, b) => DateTime.parse(a['dateTime'] as String)
          .compareTo(DateTime.parse(b['dateTime'] as String)));
    });
    await _save();
    if (notificationsEnabled && dateTime.isAfter(DateTime.now())) {
      try {
        await ReminderNotificationService.schedule(
          id: id,
          title: reminder['title'] as String,
          category: reminder['category'] as String,
          dateTime: dateTime,
        );
        _message(tr('Reminder saved.'));
      } catch (_) {
        _message(tr('Could not schedule notification.'));
      }
    } else {
      _message(tr('Reminder saved, but notifications are off. Enable notifications to receive an alert.'));
    }
  }

  Future<void> _toggleDone(int index, bool done) async {
    final item = reminders[index];
    setState(() => item['done'] = done);
    await _save();
    if (done) {
      await ReminderNotificationService.cancel(item['notificationId'] as int);
      _message(tr('Reminder completed'));
    } else if (notificationsEnabled) {
      final date = DateTime.tryParse(item['dateTime']?.toString() ?? '');
      if (date != null && date.isAfter(DateTime.now())) {
        await ReminderNotificationService.schedule(
          id: item['notificationId'] as int,
          title: item['title'].toString(),
          category: item['category'].toString(),
          dateTime: date,
        );
      }
    }
  }

  Future<void> _deleteReminder(int index) async {
    final item = reminders[index];
    await ReminderNotificationService.cancel(item['notificationId'] as int);
    setState(() => reminders.removeAt(index));
    await _save();
  }

  String _dateText(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}  ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Reminders & Notifications')),
        backgroundColor: green,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addReminder,
        backgroundColor: green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_alert),
        label: Text(tr('Add reminder')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(17)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.notifications_active_outlined, color: Colors.white, size: 34),
                const SizedBox(height: 9),
                Text(tr('Farm reminders'), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text(tr('Add reminders for irrigation, fertilizer, spraying, crop work or machinery service.'),
                    style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 13),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _enableNotifications,
                    icon: Icon(notificationsEnabled ? Icons.notifications_active : Icons.notifications_off),
                    label: Text(tr(notificationsEnabled ? 'Notifications are enabled on this phone.' : 'Enable notifications')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (loading)
            const Center(child: CircularProgressIndicator())
          else if (reminders.isEmpty)
            Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(children: [
                  const Icon(Icons.event_note, size: 42, color: green),
                  const SizedBox(height: 10),
                  Text(tr('No reminders yet'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                  const SizedBox(height: 5),
                  Text(tr('Add reminders for irrigation, fertilizer, spraying, crop work or machinery service.'),
                      textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
                ]),
              ),
            )
          else ...reminders.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final date = DateTime.tryParse(item['dateTime']?.toString() ?? '') ?? DateTime.now();
            final done = item['done'] == true;
            final overdue = !done && date.isBefore(DateTime.now());
            return Card(
              color: Colors.white,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 9),
              child: ListTile(
                leading: Checkbox(
                  value: done,
                  activeColor: green,
                  onChanged: (value) => _toggleDone(index, value ?? false),
                ),
                title: Text(item['title']?.toString() ?? '',
                    style: TextStyle(fontWeight: FontWeight.bold,
                        decoration: done ? TextDecoration.lineThrough : null)),
                subtitle: Text('${tr(item['category']?.toString() ?? 'Custom')} • ${_dateText(date)}\n${tr(done ? 'Completed' : overdue ? 'Overdue' : 'Due')}',
                    style: TextStyle(color: overdue ? Colors.red : Colors.black54)),
                isThreeLine: true,
                trailing: IconButton(
                  tooltip: tr('Delete'),
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _deleteReminder(index),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ReminderDialog extends StatefulWidget {
  const _ReminderDialog();

  @override
  State<_ReminderDialog> createState() => _ReminderDialogState();
}

class _ReminderDialogState extends State<_ReminderDialog> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  String _category = 'Crop activity';
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 8, minute: 0);

  static const categories = [
    'Crop activity', 'Irrigation', 'Fertilizer', 'Spraying', 'Machinery service', 'Custom'
  ];

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(DateTime.now()) ? DateTime.now() : _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(tr('Add reminder')),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              controller: _title,
              decoration: InputDecoration(labelText: tr('Reminder title'), border: const OutlineInputBorder()),
              validator: (value) => value == null || value.trim().isEmpty ? tr('Reminder title') : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: InputDecoration(labelText: tr('Category'), border: const OutlineInputBorder()),
              items: categories.map((value) => DropdownMenuItem(value: value, child: Text(tr(value)))).toList(),
              onChanged: (value) => setState(() => _category = value ?? 'Custom'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_month),
              label: Text('${tr('Date')}: ${_date.day.toString().padLeft(2, '0')}/${_date.month.toString().padLeft(2, '0')}/${_date.year}'),
            ),
            OutlinedButton.icon(
              onPressed: _pickTime,
              icon: const Icon(Icons.access_time),
              label: Text('${tr('Time')}: ${_time.format(context)}'),
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('Cancel'))),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            final dateTime = DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);
            if (!dateTime.isAfter(DateTime.now())) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('Choose a future date and time.'))));
              return;
            }
            Navigator.pop(context, {
              'title': _title.text.trim(),
              'category': _category,
              'dateTime': dateTime,
            });
          },
          child: Text(tr('Save reminder')),
        ),
      ],
    );
  }
}
