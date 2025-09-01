import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/mood_repository.dart';
import '../models/mood_entry.dart';
import '../widgets/app_drawer.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  double _averageMood(List<MoodEntry> entries) {
    if (entries.isEmpty) return 0;
    final sum = entries.map((e) => e.mood).reduce((a, b) => a + b);
    return sum / entries.length;
  }

  List<MoodEntry> _lastWeekEntries(List<MoodEntry> entries) {
    final now = DateTime.now();
    final cutoff = now.subtract(const Duration(days: 7));
    return entries.where((e) => e.date.isAfter(cutoff)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final repo = MoodRepository.instance;

    return Scaffold(
      appBar: AppBar(title: const Text("TheraApp")),
      drawer: const AppDrawer(),
      body: ValueListenableBuilder<List<MoodEntry>>(
        valueListenable: repo.entries,
        builder: (context, entries, _) {
          final lastWeek = _lastWeekEntries(entries);
          final avg = _averageMood(lastWeek);
          final lastEntry = entries.isNotEmpty
              ? (entries..sort((a, b) => b.date.compareTo(a.date))).first
              : null;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Twój mini-dashboard",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            "📊 Średnie samopoczucie (ostatni tydzień): ${avg.toStringAsFixed(2)}"),
                        const SizedBox(height: 8),
                        Text(
                            "📝 Liczba wpisów w ostatnim tygodniu: ${lastWeek.length}"),
                        const SizedBox(height: 8),
                        if (lastEntry != null)
                          Text(
                              "📅 Ostatni wpis: ${DateFormat('yyyy-MM-dd HH:mm').format(lastEntry.date)} • Nastrój ${lastEntry.mood}"),
                        if (lastEntry == null)
                          const Text("Brak wpisów jeszcze."),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
