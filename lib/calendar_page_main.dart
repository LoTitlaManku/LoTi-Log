
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'dart:convert';

import 'themes.dart';
import 'signals.dart';
import 'models.dart';


class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  _CalendarPageState createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  List<Map<String, dynamic>> _allTrackers = [];

  @override
  void initState() {
    super.initState();
    trackerRefreshSignal.addListener(_loadCalendarData);
    _loadCalendarData();
  }

  Future<void> _loadCalendarData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? trackersJson = prefs.getString('tracker_list'); 

    if (trackersJson != null) {
      setState(() {
        _allTrackers = List<Map<String, dynamic>>.from(jsonDecode(trackersJson));
      });
    }
  }

  Color _parseColor(String colorStr) { // Colour format "4280391411"
    try {
      return Color(int.parse(colorStr));
    } catch (_) {
      return Colors.grey; // Fallback
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text("Timeline"), backgroundColor: Colors.black,),
      body: TableCalendar(
        eventLoader: _getEventsForDay,
        rowHeight: 75,
        calendarBuilders: CalendarBuilders(
          markerBuilder: (context, date, events) {
            if (events.isEmpty) return const SizedBox();
            final eventList = events.cast<CalendarEvent>();

            return Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: eventList.take(3).map((event) {
                // Logic for bar shape
                BorderRadius borderRadius = BorderRadius.circular(4);
                EdgeInsets margin = const EdgeInsets.symmetric(horizontal: 4, vertical: 0.5);

                if (event.isRange) {
                  margin = const EdgeInsets.symmetric(vertical: 0.5);
                  if (event.isStart && !event.isEnd) {
                    borderRadius = const BorderRadius.only(topLeft: Radius.circular(4), bottomLeft: Radius.circular(4));
                    margin = const EdgeInsets.only(left: 4, top: 1, bottom: 1);
                  } else if (event.isEnd && !event.isStart) {
                    borderRadius = const BorderRadius.only(topRight: Radius.circular(4), bottomRight: Radius.circular(4));
                    margin = const EdgeInsets.only(right: 4, top: 1, bottom: 1);
                  } else if (!event.isStart && !event.isEnd) {
                    borderRadius = BorderRadius.zero; // Middle of a range
                    margin = const EdgeInsets.symmetric(vertical: 0.5);
                  }
                }

                return Container(
                  height: 14,
                  width: double.infinity,
                  margin: margin,
                  decoration: BoxDecoration(
                    color: event.color.withAlpha(50),
                    borderRadius: borderRadius,
                  ),
                  child: Center(
                    child: Text(
                      event.title.length > 7 ? event.title.substring(0, 7) : event.title,
                      style: TextStyle(color: Color.lerp(event.color, Colors.white, 0.35), fontSize: 8, fontWeight: FontWeight.bold, fontFamily: "Inter"),
                      overflow: TextOverflow.clip,
                      maxLines: 1,
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
        
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: _focusedDay,
        calendarFormat: _calendarFormat,
        
        // Styling
        calendarStyle: const CalendarStyle(
          todayDecoration: BoxDecoration(color: AppColors.accentPurple, shape: BoxShape.circle),
          selectedDecoration: BoxDecoration(color: Colors.orangeAccent, shape: BoxShape.circle),
          markerDecoration: BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle), // Dot color
        ),

        // Range Support
        rangeSelectionMode: RangeSelectionMode.toggledOn,
        onRangeSelected: (start, end, focusedDay) {
        },

        onFormatChanged: (format) {
          setState(() {
            _calendarFormat = format;
          });
        },
      ),
    );
  }

  List<CalendarEvent> _getEventsForDay(DateTime day) {
    List<CalendarEvent> eventsForThisDay = [];

    for (var trackerMap in _allTrackers) {
      final String type = trackerMap['type'] ?? "";
      final List<dynamic> entries = trackerMap['entries'] ?? [];
      final String trackerName = trackerMap['name'] ?? 'Untitled';
      final Color trackerColor = _parseColor(trackerMap['color']?.toString() ?? '0xFFFFFFFF');

      for (var entry in entries) {
        try {
          // Handle Single Date Entries
          if (type == "Date list" || type == "Multi-Item Date List") {
            DateTime entryDate;
            if (entry['date'] is int) {
              entryDate = DateTime.fromMillisecondsSinceEpoch(entry['date']);
            } else {
              entryDate = DateTime.parse(entry['date'].toString());
            }

            if (_isSameDay(day, entryDate)) {
              eventsForThisDay.add(CalendarEvent(trackerName, trackerColor));
            }
          } 
          
          // Handle Date Range Entries
          else if (type == "Date range" || type == "Multi-Item Date Range") {
            DateTime start;
            DateTime? end;

            DateTime now = DateTime.now();
            DateTime todayMidnight = DateTime(now.year, now.month, now.day);

            DateTime effectiveEnd = end ?? todayMidnight;

            // Parse Start Date
            if (entry['date'] is int) {
              start = DateTime.fromMillisecondsSinceEpoch(entry['date']);
            } else {
              start = DateTime.parse(entry['date'].toString());
            }

            // Range logic
            bool isStart = _isSameDay(day, start);
            bool isEnd = (end != null) ? _isSameDay(day, end) : false;

            if (isStart || (day.isAfter(start) && day.isBefore(effectiveEnd.add(const Duration(days: 1))))) {
              eventsForThisDay.add(CalendarEvent(
                entry['title'] ?? trackerName, // Entry title or Tracker Name
                trackerColor,
                isRange: true,
                isStart: isStart,
                isEnd: isEnd,
              ));
            }
          }
        } catch (e) {
          debugPrint("Error parsing entry for $trackerName: $e");
        }
      }
    }
    return eventsForThisDay;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}