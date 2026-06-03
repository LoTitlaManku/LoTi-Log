
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'themes.dart';
import 'models.dart';

// #########################################################################################

class MultiDateRangeDetailPage extends StatefulWidget {
  final Tracker tracker;
  final Function() onUpdate;
  final bool openAddDialog;

  const MultiDateRangeDetailPage({super.key, required this.tracker, required this.onUpdate, this.openAddDialog = false});

  @override
  State<MultiDateRangeDetailPage> createState() => _MultiDateRangeDetailPageState();
}

class _MultiDateRangeDetailPageState extends State<MultiDateRangeDetailPage> {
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

  Future<void> _launchUrl(String urlString) async {
    // Ensure the string has a scheme
    String finalUrlString = urlString.trim();
    if (!finalUrlString.startsWith('http://') && !finalUrlString.startsWith('https://')) {
      finalUrlString = 'https://$finalUrlString';
    }

    final Uri url = Uri.parse(finalUrlString);

    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        // Use a ScaffoldMessenger instead of throwing an exception to avoid a crash
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open the link.')),
          );
        }
      }
    } catch (e) {
      debugPrint('Error launching URL: $e');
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

    final TextEditingController titleController = TextEditingController(text: existingTrackerEntry?.title ?? "");
    final TextEditingController noteController = TextEditingController(text: existingTrackerEntry?.note ?? "");
    final TextEditingController urlController = TextEditingController(text: existingTrackerEntry?.url ?? "");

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
              // Entry title field
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
                child: TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    hintText: "Title *",
                    hintStyle: TextStyle(color: AppColors.faintPurple.withAlpha(80), fontSize: 18, fontFamily: "Inter"),

                    // Default border
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(color: AppColors.faintPurple.withAlpha(70)),
                    ),

                    // Border when field is in focus
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(color: AppColors.faintPurple.withAlpha(150)),
                    ),

                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  ),
                  style: const TextStyle(fontSize: 14, fontFamily: "Inter"),
                ),
              ),

              // Optional "Notes" field
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 0.0),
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

              // Optional "link" field
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                child: TextField(
                  controller: urlController,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: "Add a link (optional)",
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

              // Start date row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Row(
                  children: [
                    Text("Start:", style: TextStyle(fontSize: 16, fontFamily: "Inter")),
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
                        style: TextStyle(fontSize: 16),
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
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                  ],
                ),
              ),

              // End date row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Row(
                  children: [
                    Text("End:", style: TextStyle(fontSize: 16, fontFamily: "Inter")),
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
                        style: TextStyle(fontSize: 16),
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
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                  ],
                ),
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
                if (titleController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Title is required to save.", style: TextStyle(color: Colors.white)), 
                      backgroundColor: AppColors.faintPurple,
                    ),
                  );
                  return; // Stops the save process if title is empty
                }

                DateTime finalStart = DateTime(startDate.year, startDate.month, startDate.day, showTime ? startTime.hour : 0, showTime ? startTime.minute : 0);
                
                DateTime? finalEnd;
                if (endDate != null) {
                  finalEnd = DateTime(endDate!.year, endDate!.month, endDate!.day, showTime ? endTime.hour : 0, showTime ? endTime.minute : 0);
                }

                setState(() {
                  if (isEdit) {
                    int index = widget.tracker.entries.indexOf(existingTrackerEntry);
                    widget.tracker.entries[index] = TrackerEntry(
                      date: finalStart, 
                      endDate: finalEnd,
                      title: titleController.text.trim(),
                      note: noteController.text.trim().isEmpty ? null : noteController.text.trim(),
                      url: urlController.text.trim().isEmpty ? null : urlController.text.trim(),
                    );
                  } else {
                    widget.tracker.entries.add(TrackerEntry(
                      date: finalStart, 
                      endDate: finalEnd,
                      title: titleController.text.trim(),
                      note: noteController.text.trim().isEmpty ? null : noteController.text.trim(),
                      url: urlController.text.trim().isEmpty ? null : urlController.text.trim(),
                    ));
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
                  items: ["Start Date Descending", "Start Date Ascending", "Alphabetically", "Reverse Alphabetically", "End Date Descending", "End Date Ascending"]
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
        case "Alphabetically":
          // Treat null or empty titles as "~~~~~~~~~~~~~~~~~" to push them to the end
          final aTitle = a.title?.toLowerCase() ?? "~~~~~~~~~~~~~~~~~";
          final bTitle = b.title?.toLowerCase() ?? "~~~~~~~~~~~~~~~~~";
          return aTitle.compareTo(bTitle);
        case "Reverse Alphabetically":
          final aTitle = a.title?.toLowerCase() ?? "~~~~~~~~~~~~~~~~~";
          final bTitle = b.title?.toLowerCase() ?? "~~~~~~~~~~~~~~~~~";
          return bTitle.compareTo(aTitle);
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
              // Format date of each entry
              final trackerEntry = displayEntries[index];
              final hasUrl = trackerEntry.url != null && trackerEntry.url!.isNotEmpty;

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
                // Title
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: hasUrl ? () => _launchUrl(trackerEntry.url!) : () => _showAddEntryDialog(existingTrackerEntry: trackerEntry),
                      child: Text(
                        trackerEntry.title ?? "Untitled", 
                        style: TextStyle(
                          fontSize: 16, 
                          color: hasUrl ? AppColors.faintPurple : Colors.white,
                          decoration: hasUrl ? TextDecoration.underline : TextDecoration.none,
                        ),
                      ),
                    ),
                  ],
                ),
                // Date
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Datetime display row
                    Row(
                      children: [
                        // Start Date Column
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text("$startText $startTimeText", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                        const Padding(padding: EdgeInsets.symmetric(horizontal: 8.0), child: Text("–", style: TextStyle(fontSize: 12, color: Colors.grey))),

                        // End Date Column
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("$endText $endTimeText", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                      ],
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
