import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../data/mood_repository.dart';
import '../models/mood_entry.dart';
import '../widgets/app_drawer.dart';

enum StatsRange { week, twoWeeks, month, quarter, halfYear, year }

extension StatsRangeExt on StatsRange {
  String get label {
    switch (this) {
      case StatsRange.week:
        return "1 tydzień";
      case StatsRange.twoWeeks:
        return "2 tygodnie";
      case StatsRange.month:
        return "1 miesiąc";
      case StatsRange.quarter:
        return "3 miesiące";
      case StatsRange.halfYear:
        return "6 miesięcy";
      case StatsRange.year:
        return "1 rok";
    }
  }

  Duration get duration {
    switch (this) {
      case StatsRange.week:
        return const Duration(days: 7);
      case StatsRange.twoWeeks:
        return const Duration(days: 14);
      case StatsRange.month:
        return const Duration(days: 30);
      case StatsRange.quarter:
        return const Duration(days: 90);
      case StatsRange.halfYear:
        return const Duration(days: 182);
      case StatsRange.year:
        return const Duration(days: 365);
    }
  }
}

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  StatsRange _selectedRange = StatsRange.week;

  List<MoodEntry> _filterEntries(List<MoodEntry> entries) {
    final now = DateTime.now();
    final cutoff = now.subtract(_selectedRange.duration);
    return entries.where((e) => e.date.isAfter(cutoff)).toList();
  }

  double _averageMood(List<MoodEntry> entries) {
    if (entries.isEmpty) return 0;
    final sum = entries.map((e) => e.mood).reduce((a, b) => a + b);
    return sum / entries.length;
  }

  @override
  Widget build(BuildContext context) {
    final repo = MoodRepository.instance;

    return Scaffold(
      appBar: AppBar(title: const Text("Statystyki")),
      drawer: const AppDrawer(),
      body: ValueListenableBuilder<List<MoodEntry>>(
        valueListenable: repo.entries,
        builder: (context, entries, _) {
          final filtered = _filterEntries(entries);
          final avg = _averageMood(filtered);

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text("Zakres: ",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w500)),
                    const SizedBox(width: 8),
                    DropdownButton<StatsRange>(
                      value: _selectedRange,
                      items: StatsRange.values
                          .map((r) => DropdownMenuItem(
                                value: r,
                                child: Text(r.label),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedRange = val;
                          });
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text("Liczba wpisów: ${filtered.length}",
                    style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 16),
                Text("Średnie samopoczucie: ${avg.toStringAsFixed(2)}",
                    style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 24),
                if (filtered.isEmpty)
                  const Text(
                    "Brak danych w wybranym zakresie",
                    style: TextStyle(color: Colors.grey),
                  ),
                if (filtered.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const Text("Wykres nastroju",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 250,
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(show: true),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles:
                                SideTitles(showTitles: true, reservedSize: 28),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 32,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index < 0 || index >= filtered.length)
                                  return const SizedBox();
                                return Text(DateFormat('MM-dd')
                                    .format(filtered[index].date));
                              },
                            ),
                          ),
                          rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                        ),
                        minY: 1,
                        maxY: 5,
                        lineBarsData: [
                          LineChartBarData(
                            isCurved: true,
                            color: Colors.teal,
                            barWidth: 3,
                            dotData: FlDotData(show: true),
                            spots: [
                              for (int i = 0; i < filtered.length; i++)
                                FlSpot(
                                    i.toDouble(), filtered[i].mood.toDouble()),
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
