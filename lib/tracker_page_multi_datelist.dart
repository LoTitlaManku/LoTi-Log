
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'themes.dart';
import 'models.dart';

// #########################################################################################

class MultiDateListDetailPage extends StatefulWidget {
  final Tracker tracker;
  final Function() onUpdate;
  final bool openAddDialog;

  const MultiDateListDetailPage({super.key, required this.tracker, required this.onUpdate, this.openAddDialog = false});

  @override
  State<MultiDateListDetailPage> createState() => _MultiDateListDetailPageState();
}

class _MultiDateListDetailPageState extends State<MultiDateListDetailPage> {
  String sortOption = "Date Descending"; 
  DateTime? filterAfter;
  DateTime? filterBefore;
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

    DateTime selectedDate = existingTrackerEntry?.date ?? DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.fromDateTime(existingTrackerEntry?.date ?? DateTime.now());
    bool showTime = existingTrackerEntry != null ? !(existingTrackerEntry.date.hour == 0 && existingTrackerEntry.date.minute == 0) : true;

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

              // Datetime picker row
              Row(
                children: [
                  // Date picker button
                  TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) setDialogState(() => selectedDate = picked);
                    },
                    child: Text(
                      "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}", 
                      style: TextStyle(fontSize: 17),
                      ),
                  ),
                  // Time picker button (only shows if showTime is true)
                  if (showTime)
                    TextButton(
                      onPressed: () async {
                        final picked = await showTimePicker(context: context, initialTime: selectedTime);
                        if (picked != null) setDialogState(() => selectedTime = picked);
                      },
                      child: Text(
                        selectedTime.format(context),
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

                DateTime finalDate = DateTime(selectedDate.year, selectedDate.month, selectedDate.day,
                    showTime ? selectedTime.hour : 0, showTime ? selectedTime.minute : 0);

                setState(() {
                  if (isEdit) {
                    int index = widget.tracker.entries.indexOf(existingTrackerEntry);
                    widget.tracker.entries[index] = TrackerEntry(
                      date: finalDate, 
                      title: titleController.text.trim(),
                      note: noteController.text.trim().isEmpty ? null : noteController.text.trim(),
                      url: urlController.text.trim().isEmpty ? null : urlController.text.trim(),
                    );
                  } else {
                    widget.tracker.entries.add(TrackerEntry(
                      date: finalDate, 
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
                  items: ["Date Ascending", "Date Descending", "Alphabetically", "Reverse Alphabetically", "Notes First", "Notes Last"]
                      .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                      .toList(),
                  onChanged: (val) => setDialogState(() => sortOption = val!),
                ),
                
                // Date range filter
                const SizedBox(height: 20),
                const Text("Filter Entry Date:", style: TextStyle(fontSize: 16, fontFamily: "Inter")),
                Row(
                  children: [
                    // From Date Button
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(context: context, initialDate: filterAfter ?? DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
                        if (picked != null) setDialogState(() => filterAfter = picked);
                      },
                      child: Text(filterAfter == null ? "-- From --" : "${filterAfter!.day}/${filterAfter!.month}/${filterAfter!.year}"),
                    ),
                    const Icon(Icons.arrow_forward),
                    
                    // To Date Button
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(context: context, initialDate: filterBefore ?? DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
                        if (picked != null) setDialogState(() => filterBefore = picked);
                      },
                      child: Text(filterBefore == null ? "-- To --" : "${filterBefore!.day}/${filterBefore!.month}/${filterBefore!.year}"),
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
              setState(() { sortOption = "Date Descending"; filterAfter = null; filterBefore = null; noteFilter = "Either"; timeFilter = "Either"; });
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
    if (filterAfter != null) list.removeWhere((e) => e.date.isBefore(filterAfter!));
    if (filterBefore != null) list.removeWhere((e) => e.date.isAfter(filterBefore!));
    if (noteFilter == "Notes Only") list.removeWhere((e) => e.note == null || e.note!.isEmpty);
    if (noteFilter == "No Notes") list.removeWhere((e) => e.note != null && e.note!.isNotEmpty);
    if (timeFilter == "With Time") list.removeWhere((e) => e.date.hour == 0 && e.date.minute == 0);
    if (timeFilter == "Without Time") list.removeWhere((e) => !(e.date.hour == 0 && e.date.minute == 0));

    // Sort
    list.sort((a, b) {
      switch (sortOption) {
        case "Date Descending": return b.date.compareTo(a.date);
        case "Alphabetically":
          // Treat null or empty titles as "~~~~~~~~~~~~~~~~~" to push them to the end
          final aTitle = a.title?.toLowerCase() ?? "~~~~~~~~~~~~~~~~~";
          final bTitle = b.title?.toLowerCase() ?? "~~~~~~~~~~~~~~~~~";
          return aTitle.compareTo(bTitle);
        case "Reverse Alphabetically":
          final aTitle = a.title?.toLowerCase() ?? "~~~~~~~~~~~~~~~~~";
          final bTitle = b.title?.toLowerCase() ?? "~~~~~~~~~~~~~~~~~";
          return bTitle.compareTo(aTitle);
        case "Notes first": return (b.note ?? "").compareTo(a.note ?? "");
        case "Notes last": return (a.note ?? "").compareTo(b.note ?? "");
        default: return a.date.compareTo(b.date); // Start Date Ascending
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
              bool hasTime = !(trackerEntry.date.hour == 0 && trackerEntry.date.minute == 0);
              String formattedDate = DateFormat(hasTime ? 'dd/MM/yyyy HH:mm' : 'dd/MM/yyyy').format(trackerEntry.date);
              final hasUrl = trackerEntry.url != null && trackerEntry.url!.isNotEmpty;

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
                    // Date
                    Text(formattedDate, style: const TextStyle(fontSize: 12, color: Colors.grey)),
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
