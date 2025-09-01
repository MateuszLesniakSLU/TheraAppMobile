import 'package:flutter/material.dart';
import '../data/mood_repository.dart';
import '../models/mood_entry.dart';
import 'edit_entry_screen.dart';
import '../widgets/app_drawer.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  String _fmt(DateTime d) {
    final two = (int x) => x.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
  }

  bool canEdit(MoodEntry e) {
    final now = DateTime.now();
    return e.date.year == now.year &&
        e.date.month == now.month &&
        e.date.day == now.day;
  }

  void _editNoteDialog(BuildContext context, MoodEntry entry) {
    final ctrl = TextEditingController(text: entry.note);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Edytuj notatkę"),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(labelText: "Notatka"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Anuluj"),
          ),
          TextButton(
            onPressed: () async {
              final updated = entry.copyWith(note: ctrl.text.trim());
              await MoodRepository.instance.update(updated);
              if (context.mounted) Navigator.pop(ctx);
            },
            child: const Text("Zapisz"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = MoodRepository.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Historia')),
      drawer: const AppDrawer(),
      body: ValueListenableBuilder<List<MoodEntry>>(
        valueListenable: repo.entries,
        builder: (context, list, _) {
          final items = [...list]..sort((a, b) => b.date.compareTo(a.date));
          if (items.isEmpty) {
            return const Center(child: Text('Brak wpisów'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 0),
            itemBuilder: (context, i) {
              final e = items[i];
              return ListTile(
                leading: CircleAvatar(child: Text('${e.mood}')),
                title: Text(_fmt(e.date)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Jak minął dzień: ${e.daySummary}"),
                    if (e.tookMedication && e.sideEffects.isNotEmpty)
                      Text("Skutki uboczne: ${e.sideEffects}"),
                    if (!e.tookMedication && e.whyNoMeds.isNotEmpty)
                      Text("Dlaczego nie wziąłeś leków: ${e.whyNoMeds}"),
                    if (e.note.isNotEmpty) Text("Notatka: ${e.note}"),
                    Text("Ostatnia edycja: ${_fmt(e.lastEdited)}",
                        style: const TextStyle(
                            fontSize: 12, fontStyle: FontStyle.italic)),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (canEdit(e))
                      if (canEdit(e))
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => EditEntryScreen(entry: e)),
                            );
                          },
                        ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () async {
                        await repo.delete(e.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Usunięto wpis')),
                          );
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
