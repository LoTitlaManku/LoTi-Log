
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:window_manager/window_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';


class AppColors {
  // Static colour consts
  static const Color deepPurple = Color.fromARGB(255, 50, 20, 100);
  static const Color accentPurple = Color(0xFF4F378B);
  static const Color brightPurple = Color.fromARGB(255, 150, 20, 150);
  static const Color faintPurple = Color.fromARGB(255, 200, 170, 255);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  WindowOptions windowOptions = const WindowOptions(
    size: Size(390, 844), // iPhone 13/14/15 size
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden,
  );

  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(const LotiApp());
}

class LotiApp extends StatelessWidget {
  const LotiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(primaryColor: AppColors.accentPurple),
      home: const TrackerPage(),
    );
  }
}

class TrackerPage extends StatefulWidget {
  const TrackerPage({super.key});

  @override
  State<TrackerPage> createState() => _TrackerPageState();
}

class _TrackerPageState extends State<TrackerPage> {
  List<Tracker> trackers = [Tracker(name: "Example Tracker", type: "Type 1", color: AppColors.brightPurple)];
  List<Tracker> _backupTrackers = [];

  final TextEditingController _nameController = TextEditingController();
  String _selectedType = "Type 1";
  Color _selectedColor = AppColors.brightPurple;
  final List<Color> _colorOptions = [AppColors.brightPurple, Colors.red, Colors.green, Colors.blue, Colors.orange];

  bool _isReordering = false;

  @override
  void initState() {
    super.initState();
    // Automatically load the saved data the moment the page opens
    _loadData();
  }

  // Finds the correct private folder to store data
  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> mapList = trackers.map((t) => t.toMap()).toList();
    String encodedData = jsonEncode(mapList);
    await prefs.setString('tracker_list', encodedData);
  }

  // Loads the data when the app starts
  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? encodedData = prefs.getString('tracker_list');
      if (encodedData != null) {
        List<dynamic> jsonList = jsonDecode(encodedData);
        setState(() {
          trackers = jsonList.map((item) => Tracker.fromMap(item)).toList();
        });
      }
    } catch (e) {
      debugPrint("Error loading data: $e");
    }
  }

  // This popup appears when you long-press a card
  void _showOptionsDialog(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Options: ${trackers[index].name}"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Edit option
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text("Edit Details"),
              onTap: () {
                Navigator.pop(context);
                _showAddDialog(isEdit: true, index: index);
              },
            ),

            // Delete option
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text("Delete", style: TextStyle(color: Colors.red)),
              onTap: () {
                setState(() {
                  trackers.removeAt(index);
                });
                _saveData();
                Navigator.pop(context);
              },
            ),

            // Reorder option
            ListTile(
              leading: const Icon(Icons.reorder),
              title: const Text("Reorder"),
              onTap: () {
                setState(() {
                  _backupTrackers = List.from(trackers);
                  _isReordering = true; 
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddDialog({bool isEdit = false, int? index}) {
    // If we are editing, we fill the controllers with the existing data
    if (isEdit && index != null) {
      _nameController.text = trackers[index].name;
      _selectedType = trackers[index].type;
      _selectedColor = trackers[index].color;
    } else {
      _nameController.clear();
      _selectedType = "Type 1";
      _selectedColor = AppColors.brightPurple;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEdit ? "Edit Tracker" : "Add New Tracker"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Name field
              TextField(controller: _nameController, decoration: const InputDecoration(labelText: "Tracker Name")),
              
              // Type dropdown
              DropdownButtonFormField<String>(
                value: _selectedType, 
                items: ["Type 1", "Type 2"].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (val) => setDialogState(() => _selectedType = val!),
              ),

              // Color selection row
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _colorOptions.map((c) => GestureDetector(
                  onTap: () => setDialogState(() => _selectedColor = c),
                  child: CircleAvatar(
                    backgroundColor: _selectedColor == c ? Colors.white : Colors.transparent,
                    radius: 20,
                    child: CircleAvatar(backgroundColor: c, radius: 17),
                  ),
                )).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                String name = _nameController.text.trim();
                if (name.isEmpty) return;
                setState(() {
                  if (isEdit && index != null) {
                    trackers[index] = Tracker(name: name, type: _selectedType, color: _selectedColor);
                  } else {
                    trackers.add(Tracker(name: name, type: _selectedType, color: _selectedColor));
                  }
                });
                _saveData();
                _nameController.clear();
                Navigator.pop(context);
              },
              child: Text(isEdit ? "Save" : "Add"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: DragToMoveArea(
          child: AppBar(
            title: const Text("Trackers"), 
            backgroundColor: Colors.black,
            actions: [
              if (_isReordering) ...[
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  onPressed: () {
                    setState(() {
                      trackers = List.from(_backupTrackers);
                      _isReordering = false;
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.check, color: Colors.green),
                  onPressed: () {
                    setState(() {
                      _isReordering = false;
                    });
                    _saveData();
                  },
                ),
              ]
            ],
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Expanded(
              child: ReorderableListView(
                buildDefaultDragHandles: false,
                onReorder: (int oldIndex, int newIndex) {
                  setState(() {
                    if (newIndex > oldIndex) newIndex -= 1;
                    final item = trackers.removeAt(oldIndex);
                    trackers.insert(newIndex, item);
                  });
                },
                children: [
                  for (int index = 0; index < trackers.length; index++)
                    InkWell(
                      key: ValueKey(trackers[index].name),
                      onLongPress: _isReordering ? null : () => _showOptionsDialog(index),
                      onTap: _isReordering ? null : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => TrackerDetailPage(
                            tracker: trackers[index], 
                            onUpdate: () => _saveData(), // Pass the save function
                          )),
                        ).then((_) => setState(() {})); // Refresh list on return
                      },
                      child: Card(
                        color: trackers[index].color,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.white24,
                            child: Text(trackers[index].type == "Type 1" ? "1" : "2", 
                                        style: const TextStyle(color: Colors.white)),
                          ),
                          title: Text(trackers[index].name, style: const TextStyle(color: Colors.white)),
                          subtitle: Text(trackers[index].type, style: const TextStyle(color: Colors.white70)),
                          trailing: _isReordering 
                            ? ReorderableDragStartListener(
                                index: index,
                                child: const Icon(Icons.drag_handle, color: Colors.white),
                              ) 
                            : IconButton(
                                icon: const Icon(Icons.add, color: Colors.white),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => TrackerDetailPage(
                                        tracker: trackers[index], 
                                        onUpdate: () => _saveData(),
                                        openAddDialog: true, // This tells the page to show the dialog!
                                      ),
                                    ),
                                  ).then((_) => setState(() {}));
                                },
                              ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Hide the Add button so it doesn't get in the way of reordering
            if (!_isReordering)
              FloatingActionButton(
                backgroundColor: AppColors.accentPurple,
                onPressed: () => _showAddDialog(),
                child: const Icon(Icons.add, color: Colors.white),
              ),
          ],
        ),
      ),
    );
  }
}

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

class TrackerDetailPage extends StatefulWidget {
  final Tracker tracker;
  final Function() onUpdate; // Callback to save data when entry added
  final bool openAddDialog;

  const TrackerDetailPage({super.key, required this.tracker, required this.onUpdate, this.openAddDialog = false});

  @override
  State<TrackerDetailPage> createState() => _TrackerDetailPageState();
}

class _TrackerDetailPageState extends State<TrackerDetailPage> {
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

  // For adding entries to a tracker
  void _showAddEntryDialog({TrackerEntry? existingTrackerEntry}) async {
    bool isEdit = existingTrackerEntry != null;

    DateTime selectedDate = existingTrackerEntry?.date ?? DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.fromDateTime(existingTrackerEntry?.date ?? DateTime.now());
    bool showTime = existingTrackerEntry != null ? !(existingTrackerEntry.date.hour == 0 && existingTrackerEntry.date.minute == 0) : true;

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
                        lastDate: DateTime(2100),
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
                        activeColor: AppColors.faintPurple,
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
                DateTime finalDate = DateTime(selectedDate.year, selectedDate.month, selectedDate.day,
                    showTime ? selectedTime.hour : 0, showTime ? selectedTime.minute : 0);

                setState(() {
                  if (isEdit) {
                    int index = widget.tracker.entries.indexOf(existingTrackerEntry!);
                    widget.tracker.entries[index] = TrackerEntry(date: finalDate, note: noteController.text);
                  } else {
                    widget.tracker.entries.add(TrackerEntry(date: finalDate, note: noteController.text));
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
                  items: ["Date Ascending", "Date Descending", "Notes first", "Notes last"]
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
        case "Date Ascending": return a.date.compareTo(b.date);
        case "Notes first": return (b.note ?? "").compareTo(a.note ?? "");
        case "Notes last": return (a.note ?? "").compareTo(b.note ?? "");
        default: return b.date.compareTo(a.date); // Date Descending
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
          
              // Return each entry card
              return ListTile(
                tileColor: (index % 2 == 0) ? Colors.black : Colors.grey[900],
                title: Column(
                  children: [
                    Text(formattedDate, style: const TextStyle(fontSize: 16)),
                    if (trackerEntry.note != null && trackerEntry.note!.isNotEmpty)
                      Text(trackerEntry.note!, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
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