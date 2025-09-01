import 'package:flutter/material.dart';
import '../data/mood_repository.dart';
import '../models/mood_entry.dart';

class EditEntryScreen extends StatefulWidget {
  final MoodEntry entry;
  const EditEntryScreen({super.key, required this.entry});

  @override
  State<EditEntryScreen> createState() => _EditEntryScreenState();
}

class _EditEntryScreenState extends State<EditEntryScreen> {
  final _formKey = GlobalKey<FormState>();

  late int _mood;
  late bool _tookMedication;
  late TextEditingController _sideEffectsCtrl;
  late TextEditingController _noteCtrl;
  late TextEditingController _daySummaryCtrl;
  late TextEditingController _whyNoMedsCtrl;

  @override
  void initState() {
    super.initState();
    _mood = widget.entry.mood;
    _tookMedication = widget.entry.tookMedication;
    _sideEffectsCtrl = TextEditingController(text: widget.entry.sideEffects);
    _noteCtrl = TextEditingController(text: widget.entry.note);
    _daySummaryCtrl = TextEditingController(text: widget.entry.daySummary);
    _whyNoMedsCtrl = TextEditingController(text: widget.entry.whyNoMeds);
  }

  @override
  void dispose() {
    _sideEffectsCtrl.dispose();
    _noteCtrl.dispose();
    _daySummaryCtrl.dispose();
    _whyNoMedsCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveForm() async {
    if (_formKey.currentState?.validate() ?? true) {
      final updated = widget.entry.copyWith(
        mood: _mood,
        tookMedication: _tookMedication,
        sideEffects: _tookMedication ? _sideEffectsCtrl.text.trim() : '',
        note: _noteCtrl.text.trim(),
        daySummary: _daySummaryCtrl.text.trim(),
        whyNoMeds: !_tookMedication ? _whyNoMedsCtrl.text.trim() : '',
        lastEdited: DateTime.now(),
      );

      await MoodRepository.instance.update(updated);
      if (!mounted) return;
      Navigator.pop(context); // wróć do historii
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edytuj wpis")),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Jak się czujesz (1–5)?'),
            Slider(
              value: _mood.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: '$_mood',
              onChanged: (v) => setState(() => _mood = v.toInt()),
            ),
            TextFormField(
              controller: _daySummaryCtrl,
              decoration: const InputDecoration(
                labelText: 'Jak Ci minął dzień?',
              ),
              maxLines: 3,
            ),
            SwitchListTile(
              title: const Text('Czy wziąłeś/aś lek?'),
              value: _tookMedication,
              onChanged: (v) => setState(() => _tookMedication = v),
            ),
            if (_tookMedication)
              TextFormField(
                controller: _sideEffectsCtrl,
                decoration: const InputDecoration(
                  labelText: 'Skutki uboczne (opcjonalnie)',
                ),
                maxLines: 2,
              ),
            if (!_tookMedication)
              TextFormField(
                controller: _whyNoMedsCtrl,
                decoration: const InputDecoration(
                  labelText: 'Dlaczego nie wziąłeś leków?',
                ),
                maxLines: 2,
              ),
            TextFormField(
              controller: _noteCtrl,
              decoration: const InputDecoration(
                labelText: 'Notatka (opcjonalnie)',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _saveForm,
              icon: const Icon(Icons.save),
              label: const Text('Zapisz zmiany'),
            ),
          ],
        ),
      ),
    );
  }
}
