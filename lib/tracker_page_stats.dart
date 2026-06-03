

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;

import 'models.dart';


class TrackerStatsView extends StatelessWidget {
  final Tracker tracker;

  const TrackerStatsView({super.key, required this.tracker});

  // Helper to count entries within a certain timeframe
  int _getCount(int days) {
    if (days == -1) return tracker.entries.length;
    final now = DateTime.now();
    final cutoff = now.subtract(Duration(days: days));
    return tracker.entries.where((e) => e.date.isAfter(cutoff)).length;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Summary", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          
          // Total Count Table
          Table(
            border: TableBorder.all(color: Colors.white10, borderRadius: BorderRadius.circular(8)),
            children: [
              _buildTableRow("Last 7 Days", "${_getCount(7)}"),
              _buildTableRow("Last 30 Days", "${_getCount(30)}"),
              _buildTableRow("Last Year", "${_getCount(365)}"),
              _buildTableRow("Total (All Time)", "${_getCount(-1)}"),
            ],
          ),

          const SizedBox(height: 30),
          Text("${now.year} Activity", style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          // Grid Tracker
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white.withAlpha(5), borderRadius: BorderRadius.circular(10)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(12, (m) => _buildActivityGrid(context, m + 1, now.year)),
            ),
          ),
        ],
      ),
    );
  }

  TableRow _buildTableRow(String label, String value) {
    return TableRow(
      children: [
        Padding(padding: const EdgeInsets.all(12), child: Text(label, style: const TextStyle(color: Colors.grey))),
        Padding(padding: const EdgeInsets.all(12), child: Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
      ],
    );
  }

  Widget _buildActivityGrid(BuildContext context, int month, int year) {
    final daysInMonth = DateUtils.getDaysInMonth(year, month);
    final monthName = DateFormat('MMM').format(DateTime(year, month));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3.5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 20,
            child: Transform.rotate(
              angle: -math.pi / 4, // 45 degrees counter-clockwise
              child: Text(
                monthName,
                softWrap: false,
                overflow: TextOverflow.visible,
                style: const TextStyle(
                  color: Colors.grey, 
                  fontSize: 10, 
                  fontWeight: FontWeight.bold
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ...List.generate(daysInMonth, (d) {
            final dayDate = DateTime(year, month, d + 1);
            final hasEntry = tracker.entries.any((e) => 
              e.date.year == dayDate.year && 
              e.date.month == dayDate.month && 
              e.date.day == dayDate.day);

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 1.5),
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: hasEntry ? tracker.color : Colors.white10,
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}