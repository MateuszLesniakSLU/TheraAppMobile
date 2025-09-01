import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../widgets/app_drawer.dart';
import '../data/mood_repository.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  TimeOfDay? _selectedTime;

  Future<void> _pickTime() async {
    final now = TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? now,
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
      NotificationService().scheduleDaily(picked.hour, picked.minute);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Przypomnienie ustawione na ${picked.format(context)}"),
        ),
      );
    }
  }

  Future<void> _cancelReminder() async {
    await NotificationService().cancelReminder();
    setState(() {
      _selectedTime = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Przypomnienia wyłączone")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ustawienia")),
      drawer: const AppDrawer(),
      body: ListView(
        children: [
          const ListTile(
            title: Text("Eksport danych"),
          ),
          ListTile(
            leading: const Icon(Icons.download),
            title: const Text("Eksportuj do JSON"),
            onTap: () async => await MoodRepository.instance.shareExport(),
          ),
          ListTile(
            leading: const Icon(Icons.table_chart),
            title: const Text("Eksportuj do CSV"),
            onTap: () async => await MoodRepository.instance.shareCsvExport(),
          ),
          const Divider(),
          const ListTile(
            title: Text("Przypomnienia"),
          ),
          ListTile(
            leading: const Icon(Icons.alarm),
            title: Text(
              _selectedTime != null
                  ? "Aktualnie ustawione: ${_selectedTime!.format(context)}"
                  : "Brak przypomnienia",
            ),
            onTap: _pickTime,
          ),
          if (_selectedTime != null)
            ListTile(
              leading: const Icon(Icons.cancel, color: Colors.red),
              title: const Text("Wyłącz przypomnienia"),
              onTap: _cancelReminder,
            ),
        ],
      ),
    );
  }
}
