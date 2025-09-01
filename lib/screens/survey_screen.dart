import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../data/mood_repository.dart';
import '../models/mood_entry.dart';
import '../widgets/app_drawer.dart';

class SurveyScreen extends StatefulWidget {
  const SurveyScreen({super.key});

  @override
  State<SurveyScreen> createState() => _SurveyScreenState();
}

class _SurveyScreenState extends State<SurveyScreen> {
  final _formKey = GlobalKey<FormState>();
  int _mood = 3;
  bool _tookMedication = false;

  final _sideEffectsCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final _daySummaryCtrl = TextEditingController();
  final _whyNoMedsCtrl = TextEditingController();

  @override
  void dispose() {
    _sideEffectsCtrl.dispose();
    _noteCtrl.dispose();
    _daySummaryCtrl.dispose();
    _whyNoMedsCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveForm() async {
    print('CURRENT USER: ${FirebaseAuth.instance.currentUser?.uid}');
    if (_formKey.currentState?.validate() ?? true) {
      final entry = MoodEntry.newToday(
        mood: _mood,
        tookMedication: _tookMedication,
        sideEffects: _tookMedication ? _sideEffectsCtrl.text.trim() : '',
        note: _noteCtrl.text.trim(),
        daySummary: _daySummaryCtrl.text.trim(),
        whyNoMeds: !_tookMedication ? _whyNoMedsCtrl.text.trim() : '',
      );
      await MoodRepository.instance.create(entry);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Zapisano wpis')),
      );
      _sideEffectsCtrl.clear();
      _noteCtrl.clear();
      _daySummaryCtrl.clear();
      _whyNoMedsCtrl.clear();
      setState(() {
        _mood = 3;
        _tookMedication = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ankieta'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.pushNamed(context, '/history'),
          )
        ],
      ),
      drawer: const AppDrawer(),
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
                  labelText: 'Czy wystąpiły skutki uboczne? (opcjonalnie)',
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
              label: const Text('Zapisz dzisiejszy wpis'),
            ),
          ],
        ),
      ),
    );
  }
}
