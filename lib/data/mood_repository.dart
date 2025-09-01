import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/mood_entry.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:csv/csv.dart';

class MoodRepository {
  MoodRepository._();
  static final MoodRepository instance = MoodRepository._();

  final ValueNotifier<List<MoodEntry>> entries = ValueNotifier<List<MoodEntry>>([]);

  final _firestore = FirebaseFirestore.instance;
  User? get _user => FirebaseAuth.instance.currentUser;

  Future<void> init() async {
    if (_user == null) {
      entries.value = [];
      return;
    }

    _firestore
        .collection('entries')
        .doc(_user!.uid)
        .collection('moods')
        .orderBy('date', descending: true)
        .snapshots()
        .listen((snapshot) {
      entries.value = snapshot.docs
          .map((doc) => MoodEntry.fromMap(doc.data(), id: doc.id))
          .toList();
    });
  }

  Future<String?> create(MoodEntry e) async {
    if (_user == null) return null;
    final ref = await _firestore
        .collection('entries')
        .doc(_user!.uid)
        .collection('moods')
        .add(e.toFirestore());
    entries.value = [
      ...entries.value,
      e.copyWith(id: ref.id),
    ];
    return ref.id;
  }

  Future<void> update(MoodEntry entry) async {
    if (_user == null || entry.id.isEmpty) return;
    await _firestore
        .collection('entries')
        .doc(_user!.uid)
        .collection('moods')
        .doc(entry.id)
        .update(entry.toFirestore());
  }

  Future<void> delete(String id) async {
    if (_user == null || id.isEmpty) return;
    await _firestore
        .collection('entries')
        .doc(_user!.uid)
        .collection('moods')
        .doc(id)
        .delete();
  }

  List<MoodEntry> getAllSorted() {
    final copy = [...entries.value];
    copy.sort((a, b) => b.date.compareTo(a.date));
    return copy;
  }

  Future<void> shareExport() async {
    if (_user == null) return;

    final snapshot = await _firestore
        .collection('entries')
        .doc(_user!.uid)
        .collection('moods')
        .orderBy('date', descending: true)
        .get();

    final data = snapshot.docs
        .map((doc) => MoodEntry.fromMap(doc.data(), id: doc.id).toExportMap())
        .toList();

    final jsonString = jsonEncode(data);

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/theraapp_backup.json');
    await file.writeAsString(jsonString);

    await Share.shareXFiles([XFile(file.path)], text: "Backup danych z TheraApp");
  }

  Future<void> shareCsvExport() async {
    if (_user == null) return;

    final snapshot = await _firestore
        .collection('entries')
        .doc(_user!.uid)
        .collection('moods')
        .orderBy('date', descending: true)
        .get();

    final rows = <List<dynamic>>[];

    rows.add([
      'ID',
      'Data',
      'Nastrój',
      'Leki',
      'Skutki uboczne',
      'Notatka',
      'Podsumowanie dnia',
      'Dlaczego brak leków',
      'Ostatnia edycja'
    ]);

    for (var doc in snapshot.docs) {
      final e = MoodEntry.fromMap(doc.data(), id: doc.id);
      rows.add([
        e.id,
        e.date.toIso8601String(),
        e.mood,
        e.tookMedication ? "tak" : "nie",
        e.sideEffects,
        e.note,
        e.daySummary,
        e.whyNoMeds,
        e.lastEdited.toIso8601String(),
      ]);
    }

    final csvData = const ListToCsvConverter().convert(rows);

    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/theraapp_backup.csv");
    await file.writeAsString(csvData);

    await Share.shareXFiles([XFile(file.path)], text: "Backup CSV z TheraApp");
  }
}
