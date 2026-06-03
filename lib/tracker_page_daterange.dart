
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'themes.dart';
import 'models.dart';

// #########################################################################################

class DateRangeDetailPage extends StatefulWidget {
  final Tracker tracker;
  final Function() onUpdate; // Callback to save data when entry added
  final bool openAddDialog;

  const DateRangeDetailPage({super.key, required this.tracker, required this.onUpdate, this.openAddDialog = false});

  @override
  State<DateRangeDetailPage> createState() => _DateRangeDetailPageState();
}

class _DateRangeDetailPageState extends State<DateRangeDetailPage> {
  String sortOption = "Start Date Descending"; 
  DateTime? filterStartAfter;
  DateTime? filterStartBefore;
  DateTime? filterEndAfter;
  DateTime? filterEndBefore;
  String noteFilter = "Either"; // "Notes Only", "No Notes", "Either"
  String timeFilter = "Either"; // "With Time", "Without Time", "Either"

  @override
  void initState() {
    super.initState();
    // Trigger the dialog after the first frame builds
    if (widget.openAddDialog) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showAddEntryDialog());
    }
  }

  // For adding entries to a tracker
  void _showAddEntryDialog({TrackerEntry? existingTrackerEntry}) async {
    bool isEdit = existingTrackerEntry != null;

    // Start date logic
    DateTime startDate = existingTrackerEntry?.date ?? DateTime.now();
    TimeOfDay startTime = TimeOfDay.fromDateTime(startDate);
    
    // End date logic (Optional)
    DateTime? endDate = existingTrackerEntry?.endDate;
    TimeOfDay endTime = endDate != null 
        ? TimeOfDay.fromDateTime(endDate) 
        : TimeOfDay.fromDateTime(DateTime.now().add(const Duration(hours: 1)));

    bool showTime = existingTrackerEntry != null 
        ? !(existingTrackerEntry.date.hour == 0 && existingTrackerEntry.date.minute == 0) 
        : true;

    final TextEditingController noteController = TextEditingController(text: existingTrackerEntry?.note ?? "");

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          actionsAlignment: MainAxisAlignment.spaceBetween,

          // Title of popup
          title: Center(
            child: Text(
              isEdit ? "Edit Entry" : "Add entry",
              style: TextStyle(fontSize: 22, fontFamily: "Inter"),
            ),
          ),
          
          // Content of popup
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              // Start date row
              Row(
                children: [
                  Text("Start:", style: TextStyle(fontSize: 17, fontFamily: "Inter")),
                  const Spacer(),
                  // Date picker button
                  TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: startDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) setDialogState(() => startDate = picked);
                    },
                    child: Text(
                      "${startDate.day}/${startDate.month}/${startDate.year}", 
                      style: TextStyle(fontSize: 17),
                      ),
                  ),
                  // Time picker button
                  if (showTime)
                    TextButton(
                      onPressed: () async {
                        final picked = await showTimePicker(context: context, initialTime: startTime);
                        if (picked != null) setDialogState(() => startTime = picked);
                      },
                      child: Text(
                        startTime.format(context),
                        style: TextStyle(fontSize: 17),
                      ),
                    ),
                ],
              ),

              // End date row
              Row(
                children: [
                  Text("End:", style: TextStyle(fontSize: 17, fontFamily: "Inter")),
                  const Spacer(),
                  // Date picker button
                  TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: endDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) setDialogState(() => endDate = picked);
                    },
                    child: Text(
                      "${endDate?.day}/${endDate?.month}/${endDate?.year}", 
                      style: TextStyle(fontSize: 17),
                      ),
                  ),
                  // Time picker button
                  if (showTime)
                    TextButton(
                      onPressed: () async {
                        final picked = await showTimePicker(context: context, initialTime: endTime);
                        if (picked != null) setDialogState(() => endTime = picked);
                      },
                      child: Text(
                        endTime.format(context),
                        style: TextStyle(fontSize: 17),
                      ),
                    ),
                ],
              ),
              
              // Toggle to show/hide time picker
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Row(
                  children: [
                    const Text("Show time", style: TextStyle(fontSize: 15, fontFamily: "Inter")),
                    const Spacer(),
                    Transform.scale(
                      scale: 0.8,
                      child: Switch(
                        value: showTime,
                        onChanged: (val) => setDialogState(() => showTime = val),
                        activeTrackColor: AppColors.faintPurple,
                      ),
                    ),
                  ],
                ),
              ),
            
              // Optional "Notes" field
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                child: TextField(
                  controller: noteController,
                  decoration: InputDecoration(
                    hintText: "Add a note (optional)",
                    hintStyle: TextStyle(color: AppColors.faintPurple.withAlpha(80), fontFamily: "Inter"),

                    // Default border
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(color: AppColors.faintPurple.withAlpha(20)),
                    ),

                    // Border when field is in focus
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(color: AppColors.faintPurple.withAlpha(70)),
                    ),

                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  ),
                  style: const TextStyle(fontSize: 14, fontFamily: "Inter"),
                ),
              ),

            ],
          ),
          
          // Action buttons bottom of popup (Cancel, Delete, Save)
          actions: [
            // Cancel button
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")
            ),
            
            // Delete button
            if (isEdit)
            TextButton(
              onPressed: () {
                setState(() => widget.tracker.entries.remove(existingTrackerEntry));
                widget.onUpdate();
                Navigator.pop(context);
              },
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
            
            // Confirm button (Add or Save)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepPurple,
              ),
              onPressed: () {
                DateTime finalStart = DateTime(startDate.year, startDate.month, startDate.day, showTime ? startTime.hour : 0, showTime ? startTime.minute : 0);
                
                DateTime? finalEnd;
                if (endDate != null) {
                  finalEnd = DateTime(endDate!.year, endDate!.month, endDate!.day, showTime ? endTime.hour : 0, showTime ? endTime.minute : 0);
                }

                setState(() {
                  if (isEdit) {
                    int index = widget.tracker.entries.indexOf(existingTrackerEntry);
                    widget.tracker.entries[index] = TrackerEntry(date: finalStart, endDate: finalEnd, note: noteController.text);
                  } else {
                    widget.tracker.entries.add(TrackerEntry(date: finalStart, endDate: finalEnd, note: noteController.text));
                  }
                });
                widget.onUpdate();
                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        
        ),
      ),
    );
  }

  // For sorting and filtering entries
  void _showFilterMenu() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Sorting dropdown
                const Text("Sort By:", style: TextStyle(fontSize: 16, fontFamily: "Inter")),
                DropdownButton<String>(
                  value: sortOption,
                  isExpanded: true,
                  items: ["Start Date Descending", "Start Date Ascending", "End Date Descending", "End Date Ascending", "Notes First", "Notes Last"]
                      .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                      .toList(),
                  onChanged: (val) => setDialogState(() => sortOption = val!),
                ),
                
                // Start date range filter
                const SizedBox(height: 20),
                const Text("Filter Start Date:", style: TextStyle(fontSize: 16, fontFamily: "Inter")),
                Row(
                  children: [
                    // From Date Button
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(context: context, initialDate: filterStartAfter ?? DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
                        if (picked != null) setDialogState(() => filterStartAfter = picked);
                      },
                      child: Text(filterStartAfter == null ? "-- From --" : "${filterStartAfter!.day}/${filterStartAfter!.month}/${filterStartAfter!.year}"),
                    ),
                    const Icon(Icons.arrow_forward),
                    
                    // To Date Button
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(context: context, initialDate: filterStartBefore ?? DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
                        if (picked != null) setDialogState(() => filterStartBefore = picked);
                      },
                      child: Text(filterStartBefore == null ? "-- To --" : "${filterStartBefore!.day}/${filterStartBefore!.month}/${filterStartBefore!.year}"),
                    ),
                  ],
                ),

                // End date range filter
                const SizedBox(height: 20),
                const Text("Filter End Date:", style: TextStyle(fontSize: 16, fontFamily: "Inter")),
                Row(
                  children: [
                    // From Date Button
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(context: context, initialDate: filterEndAfter ?? DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
                        if (picked != null) setDialogState(() => filterEndAfter = picked);
                      },
                      child: Text(filterEndAfter == null ? "-- From --" : "${filterEndAfter!.day}/${filterEndAfter!.month}/${filterEndAfter!.year}"),
                    ),
                    const Icon(Icons.arrow_forward),
                    
                    // To Date Button
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(context: context, initialDate: filterEndBefore ?? DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
                        if (picked != null) setDialogState(() => filterEndBefore = picked);
                      },
                      child: Text(filterEndBefore == null ? "-- To --" : "${filterEndBefore!.day}/${filterEndBefore!.month}/${filterEndBefore!.year}"),
                    ),
                  ],
                ),


                // Note presence filter
                const SizedBox(height: 20),
                const Text("Filter Notes:", style: TextStyle(fontSize: 16, fontFamily: "Inter")),
                DropdownButton<String>(
                  value: noteFilter,
                  isExpanded: true,
                  items: ["Either", "Notes Only", "No Notes"]
                      .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                      .toList(),
                  onChanged: (val) => setDialogState(() => noteFilter = val!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () {
              // Default options
              setState(() { 
                sortOption = "Start Date Descending"; 
                filterStartAfter = null; filterStartBefore = null; 
                filterEndAfter = null; filterEndBefore = null; 
                noteFilter = "Either"; timeFilter = "Either"; 
              });
              Navigator.pop(context);
            }, child: const Text("Default")),
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK")),
          ],
        ),
      ),
    ).then((_) => setState(() {}));
  }

  // Helper function to apply filters and sorting to the list of entries before displaying them
  List<TrackerEntry> getFilteredAndSortedEntries() {
    List<TrackerEntry> list = List.from(widget.tracker.entries);

    // Filter
    if (filterStartAfter != null) list.removeWhere((e) => e.date.isBefore(filterStartAfter!));
    if (filterStartBefore != null) list.removeWhere((e) => e.date.isAfter(filterStartBefore!));
    if (filterEndAfter != null) list.removeWhere((e) => e.endDate?.isBefore(filterEndAfter!) ?? false);
    if (filterEndBefore != null) list.removeWhere((e) => e.endDate?.isAfter(filterEndBefore!) ?? false);
    if (noteFilter == "Notes Only") list.removeWhere((e) => e.note == null || e.note!.isEmpty);
    if (noteFilter == "No Notes") list.removeWhere((e) => e.note != null && e.note!.isNotEmpty);
    if (timeFilter == "With Time") list.removeWhere((e) => e.date.hour == 0 && e.date.minute == 0);
    if (timeFilter == "Without Time") list.removeWhere((e) => !(e.date.hour == 0 && e.date.minute == 0));

    // Sort
    list.sort((a, b) {
      switch (sortOption) {
        case "Start Date Descending":
          return b.date.compareTo(a.date);
        case "End Date Ascending":
          // Treat null (ongoing) as the latest possible date
          DateTime aEnd = a.endDate ?? DateTime(2100);
          DateTime bEnd = b.endDate ?? DateTime(2100);
          return aEnd.compareTo(bEnd);
        case "End Date Descending":
          DateTime aEnd = a.endDate ?? DateTime(2100);
          DateTime bEnd = b.endDate ?? DateTime(2100);
          return bEnd.compareTo(aEnd);
        default:
          return a.date.compareTo(b.date); // Start Date Ascending
      }
    });
    return list;
  }

  // Main detail page UI
  @override
  Widget build(BuildContext context) {
    final displayEntries = getFilteredAndSortedEntries();
    
    return Scaffold(
      backgroundColor: Colors.black,

      // Top navigation items
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 16),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(widget.tracker.name),
        actions: [IconButton(icon: const Icon(Icons.menu), onPressed: _showFilterMenu)],
      ),

      // List of entries
      body: Stack(
        children: [
          // Entry tile rendering
          ListView.builder(
            itemCount: displayEntries.length,
            itemBuilder: (context, index) {
              final trackerEntry = displayEntries[index];
              bool hasTime = !(trackerEntry.date.hour == 0 && trackerEntry.date.minute == 0);
              
              DateFormat dateFormat = DateFormat('dd/MM/yyyy');
              DateFormat timeFormat = DateFormat('HH:mm');

              String startText = dateFormat.format(trackerEntry.date);
              String startTimeText = hasTime ? timeFormat.format(trackerEntry.date) : "";
              
              String endText = trackerEntry.endDate != null ? dateFormat.format(trackerEntry.endDate!) : "ongoing";
              String endTimeText = (trackerEntry.endDate != null && hasTime) ? timeFormat.format(trackerEntry.endDate!) : "";

              // Return each entry card
              return ListTile(
                tileColor: (index % 2 == 0) ? Colors.black : Colors.grey[900],
                title: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Datetime display row
                    Row(
                      children: [
                        // Start Date Column
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(startText, style: const TextStyle(fontSize: 14)),
                              if (hasTime) Text(startTimeText, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                        const Padding(padding: EdgeInsets.symmetric(horizontal: 8.0), child: Text("–")),

                        // End Date Column
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(endText, style: const TextStyle(fontSize: 14)),
                              if (hasTime) Text(endTimeText, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    // Note indicator (dot)
                    if (trackerEntry.note != null && trackerEntry.note!.isNotEmpty)
                      const Positioned(
                        right: 0,
                        child: Icon(
                          Icons.chat_bubble_outline,
                          size: 16,
                          color: Colors.grey,
                        ),
                      ),
                  ],
                ),
                onTap: () => _showAddEntryDialog(existingTrackerEntry: trackerEntry),
              );
            },
          ),

          // Add Entry button
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: FloatingActionButton(
                backgroundColor: AppColors.accentPurple,
                onPressed: _showAddEntryDialog,
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
