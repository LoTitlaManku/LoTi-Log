
import 'package:flutter/material.dart';

// #########################################################################################

class Tracker {
  String name;
  String type;
  bool displayOnCalendar;
  Color color;
  bool notifications;
  String? notificationFrequency;
  int? notificationHour;
  int? notificationMinute;
  DateTime? notificationDate;
  List<TrackerEntry> entries;

  Tracker({
    required this.name, 
    required this.type, 
    required this.displayOnCalendar,
    required this.color, 
    this.notifications = false,
    this.notificationFrequency,
    this.notificationHour,
    this.notificationMinute,
    this.notificationDate,
    List<TrackerEntry>? entries, 
  }) : entries = entries ?? [];

  // Converts a Tracker object into a Map so it can be saved as JSON
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type,
      'displayOnCalendar': displayOnCalendar,
      'color': color.toARGB32(),
      'notifications': notifications,
      'notificationFrequency': notificationFrequency,
      'notificationHour': notificationHour,
      'notificationMinute': notificationMinute,
      'notificationDate': notificationDate,
      'entries': entries.map((e) => e.toMap()).toList(),
    };
  }

  // Creates a Tracker object from a Map (used when loading data)
  factory Tracker.fromMap(Map<String, dynamic> map) {
    return Tracker(
      name: map['name'],
      type: map['type'],
      displayOnCalendar: map['displayOnCalendar'],
      color: Color(map['color']),
      notifications: map['notifications'] ?? false,
      notificationFrequency: map['notificationFrequency'],
      notificationHour: map['notificationHour'],
      notificationMinute: map['notificationMinute'],
      notificationDate: map['notificationDate'],
      entries: (map['entries'] as List<dynamic>?)
          ?.map((e) => TrackerEntry.fromMap(e))
          .toList() ?? [],
    );
  }
}

class TrackerEntry {
  DateTime date;
  DateTime? endDate;
  String? title;
  String? note;
  String? url;

  TrackerEntry({required this.date, this.endDate, this.title, this.note, this.url});

  Map<String, dynamic> toMap() {
    return {
      'date': date.millisecondsSinceEpoch,
      'endDate': endDate?.millisecondsSinceEpoch,
      'title': title,
      'note': note,
      'url': url,
    };
  }

factory TrackerEntry.fromMap(Map<String, dynamic> map) {
    return TrackerEntry(
      date: DateTime.fromMillisecondsSinceEpoch(map['date']),
      endDate: map['endDate'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['endDate']) 
          : null,
      title: map['title'],
      note: map['note'],
      url: map['url'],
    );
  }
}

// #########################################################################################

class CalendarEvent {
  final String title;
  final Color color;
  final bool isRange;
  final bool isStart;
  final bool isEnd;
  final DateTime startDate;
  final int duration;

  CalendarEvent(
    this.title, 
    this.color, {
    this.isRange = false, 
    this.isStart = false, 
    this.isEnd = false,
    required this.startDate,
    this.duration = 1,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CalendarEvent &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          startDate == other.startDate;

  @override
  int get hashCode => title.hashCode ^ startDate.hashCode;
}

// #########################################################################################

class UserProfile {
  String username;

  UserProfile({required this.username});

  // Convert to map for saving
  Map<String, dynamic> toMap() => {'username': username};

  // Create from map for loading
  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(username: map['username'] ?? "Guest");
  }
}
