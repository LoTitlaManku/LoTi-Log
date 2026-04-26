
import 'package:flutter/material.dart';


class Tracker {
  String name;
  String type;
  Color color;
  List<TrackerEntry> entries;

  Tracker({
    required this.name, 
    required this.type, 
    required this.color, 
    List<TrackerEntry>? entries, 
  }) : entries = entries ?? [];

  // Converts a Tracker object into a Map so it can be saved as JSON
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type,
      'color': color.value,
      'entries': entries.map((e) => {'date': e.date.millisecondsSinceEpoch, 'note': e.note}).toList(),
    };
  }

  // Creates a Tracker object from a Map (used when loading data)
  factory Tracker.fromMap(Map<String, dynamic> map) {
    return Tracker(
      name: map['name'],
      type: map['type'],
      color: Color(map['color']),
      entries: (map['entries'] as List<dynamic>?)
          ?.map((e) => TrackerEntry(
                date: DateTime.fromMillisecondsSinceEpoch(e['date']),
                note: e['note'],
              ))
          .toList() ?? [],
    );
  }
}

class TrackerEntry {
  DateTime date;
  String? note;

  TrackerEntry({required this.date, this.note});
}
