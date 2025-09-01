import 'package:cloud_firestore/cloud_firestore.dart';

class MoodEntry {
  final String id;
  final DateTime date;
  final int mood;
  final bool tookMedication;
  final String sideEffects;
  final String note;
  final String daySummary;
  final String whyNoMeds;
  final DateTime lastEdited;

  MoodEntry({
    required this.id,
    required this.date,
    required this.mood,
    required this.tookMedication,
    required this.sideEffects,
    required this.note,
    required this.daySummary,
    required this.whyNoMeds,
    required this.lastEdited,
  });

  factory MoodEntry.newToday({
    required int mood,
    required bool tookMedication,
    String sideEffects = '',
    String note = '',
    String daySummary = '',
    String whyNoMeds = '',
  }) {
    final now = DateTime.now();
    return MoodEntry(
      id: '',
      date: now,
      mood: mood,
      tookMedication: tookMedication,
      sideEffects: sideEffects,
      note: note,
      daySummary: daySummary,
      whyNoMeds: whyNoMeds,
      lastEdited: now,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'date': Timestamp.fromDate(date),
      'mood': mood,
      'tookMedication': tookMedication,
      'sideEffects': sideEffects.isNotEmpty ? sideEffects : '',
      'note': note.isNotEmpty ? note : '',
      'daySummary': daySummary.isNotEmpty ? daySummary : '',
      'whyNoMeds': whyNoMeds.isNotEmpty ? whyNoMeds : '',
      'lastEdited': Timestamp.fromDate(lastEdited),
    };
  }

  factory MoodEntry.fromMap(Map<String, dynamic> map, {String? id}) {
    return MoodEntry(
      id: id ?? '',
      date: map['date'] is Timestamp
          ? (map['date'] as Timestamp).toDate()
          : DateTime.tryParse(map['date'].toString()) ?? DateTime.now(),
      mood: map['mood'] ?? 0,
      tookMedication: map['tookMedication'] ?? false,
      sideEffects: map['sideEffects'] ?? '',
      note: map['note'] ?? '',
      daySummary: map['daySummary'] ?? '',
      whyNoMeds: map['whyNoMeds'] ?? '',
      lastEdited: map['lastEdited'] is Timestamp
          ? (map['lastEdited'] as Timestamp).toDate()
          : DateTime.tryParse(map['lastEdited']?.toString() ?? '') ??
              DateTime.now(),
    );
  }

  Map<String, dynamic> toExportMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'mood': mood,
      'tookMedication': tookMedication,
      'sideEffects': sideEffects,
      'note': note,
      'daySummary': daySummary,
      'whyNoMeds': whyNoMeds,
      'lastEdited': lastEdited.toIso8601String(),
    };
  }

  MoodEntry copyWith({
    String? id,
    DateTime? date,
    int? mood,
    bool? tookMedication,
    String? sideEffects,
    String? note,
    String? daySummary,
    String? whyNoMeds,
    DateTime? lastEdited,
  }) {
    return MoodEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      mood: mood ?? this.mood,
      tookMedication: tookMedication ?? this.tookMedication,
      sideEffects: sideEffects ?? this.sideEffects,
      note: note ?? this.note,
      daySummary: daySummary ?? this.daySummary,
      whyNoMeds: whyNoMeds ?? this.whyNoMeds,
      lastEdited: lastEdited ?? this.lastEdited,
    );
  }
}
