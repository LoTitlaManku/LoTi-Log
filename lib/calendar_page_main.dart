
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
  final DateTime _focusedDay = DateTime.now();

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
      appBar: AppBar(title: const Text("Calendar"), backgroundColor: Colors.black,),
      body: TableCalendar(
        eventLoader: _getEventsForDay,
        rowHeight: 85,
        calendarBuilders: CalendarBuilders(
          markerBuilder: (context, date, events) {
            if (events.isEmpty) return const SizedBox();
            final eventList = events.cast<CalendarEvent>();

            return Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                ...eventList.take(3).map((event) {
                  BorderRadius borderRadius = BorderRadius.circular(4);
                  EdgeInsets margin = const EdgeInsets.symmetric(horizontal: 4, vertical: 1);

                  if (event.isRange) {
                    margin = const EdgeInsets.symmetric(vertical: 1);
                    if (event.isStart && !event.isEnd) {
                      borderRadius = const BorderRadius.only(topLeft: Radius.circular(4), bottomLeft: Radius.circular(4));
                      margin = const EdgeInsets.only(left: 4, top: 1, bottom: 1);
                    } else if (event.isEnd && !event.isStart) {
                      borderRadius = const BorderRadius.only(topRight: Radius.circular(4), bottomRight: Radius.circular(4));
                      margin = const EdgeInsets.only(right: 4, top: 1, bottom: 1);
                    } else if (!event.isStart && !event.isEnd) {
                      borderRadius = BorderRadius.zero; // Middle of a range
                      margin = const EdgeInsets.symmetric(vertical: 1);
                    }
                  }

                  return Container(
                    height: 13,
                    width: double.infinity,
                    margin: margin,
                    decoration: BoxDecoration(
                      color: event.color.withAlpha(50),
                      borderRadius: borderRadius,
                    ),
                    child: Center(
                      child: Builder(
                        builder: (context) {
                          bool isFirstDayOfWeek = date.weekday == DateTime.sunday;
                          bool shouldShowText = !event.isRange || event.isStart || isFirstDayOfWeek;

                          if (shouldShowText) {
                            return Text(
                              event.title.length > 7 ? event.title.substring(0, 7) : event.title,
                              style: TextStyle(
                                color: Color.lerp(event.color, Colors.white, 0.35), 
                                fontSize: 8, 
                                fontWeight: FontWeight.bold, 
                                fontFamily: "Inter"
                              ),
                              overflow: TextOverflow.clip,
                              maxLines: 1,
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  );
                }).toList(),
              ],
            );
          },
          todayBuilder: (context, day, focusedDay) {
            return Container(
              margin: const EdgeInsets.only(bottom: 50),
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.accentPurple,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${day.day}',
                style: const TextStyle(color: Colors.white),
              ),
            );
          }, 
        ),
        
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),

        focusedDay: _focusedDay,
        calendarFormat: CalendarFormat.month,
        availableCalendarFormats: const {CalendarFormat.month: 'Month'},
        
        // Styling
        calendarStyle: const CalendarStyle(
          cellAlignment: Alignment.topCenter,
        ),
      ),
    );
  }

  DateTime? _parseDate(dynamic d) {
    if (d == null) return null;
    if (d is int) return DateTime.fromMillisecondsSinceEpoch(d);
    return DateTime.tryParse(d.toString());
  }

  List<CalendarEvent> _getEventsForDay(DateTime day) {
    List<CalendarEvent> eventsForThisDay = [];

    for (var trackerMap in _allTrackers) {
      final bool isVisible = trackerMap['displayOnCalendar'] ?? true; 
      if (!isVisible) continue;

      final String type = trackerMap['type'] ?? "";
      final List<dynamic> entries = trackerMap['entries'] ?? [];
      final String trackerName = trackerMap['name'] ?? 'Untitled';
      final Color trackerColor = _parseColor(trackerMap['color']?.toString() ?? '0xFFFFFFFF');

      for (var entry in entries) {
        try {
          if (type == "Date list" || type == "Multi-Item Date List") {
            DateTime? entryDate = _parseDate(entry['date']);
            if (entryDate != null && _isSameDay(day, entryDate)) {
              eventsForThisDay.add(CalendarEvent(
                entry['title'] ?? trackerName, 
                trackerColor,
                startDate: entryDate,
                duration: 1,
              ));
            }
          } 
          else if (type == "Date range" || type == "Multi-Item Date Range") {
            DateTime? start = _parseDate(entry['date']);
            DateTime? end = _parseDate(entry['endDate']);

            if (start == null) continue;

            DateTime todayMidnight = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
            DateTime effectiveEnd = end ?? todayMidnight;
            
            // Calculate total duration in days for sorting
            int duration = effectiveEnd.difference(start).inDays + 1;

            bool isStart = _isSameDay(day, start);
            bool isEnd = (end != null) ? _isSameDay(day, end) : false;

            if (isStart || (day.isAfter(start) && day.isBefore(effectiveEnd.add(const Duration(days: 1))))) {
              eventsForThisDay.add(CalendarEvent(
                entry['title'] ?? trackerName,
                trackerColor,
                isRange: true,
                isStart: isStart,
                isEnd: isEnd,
                startDate: start,
                duration: duration,
              ));
            }
          }
        } catch (e) {
          debugPrint("Error parsing entry: $e");
        }
      }
    }

    // 1. Remove duplicates
    var uniqueEvents = eventsForThisDay.toSet().toList();

    // 2. Sort by Priority
    uniqueEvents.sort((a, b) {
      // Rule 1: Ranges always come before single dates
      if (a.isRange != b.isRange) {
        return a.isRange ? -1 : 1;
      }

      if (a.isRange) {
        // Rule 2: Align to previous day (Earlier start dates get higher lanes)
        if (a.startDate != b.startDate) {
          return a.startDate.compareTo(b.startDate);
        }
        // Rule 3: Longest ranges first if they start on the same day
        if (a.duration != b.duration) {
          return b.duration.compareTo(a.duration);
        }
      }

      // Rule 4: Alphabetical fallback for stability
      return a.title.compareTo(b.title);
    });

    return uniqueEvents;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}