import 'package:flutter/material.dart';

void main() => runApp(const LotiApp());

class LotiApp extends StatelessWidget {
  const LotiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData.dark(),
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
  // This list holds our actual tracker data
  List<Tracker> trackers = [Tracker(name: "Example Tracker", type: "Type 1", color: Colors.purple)];

  // A temporary list to save the order of trackers before we start moving them around
  List<Tracker> _backupTrackers = [];

  final TextEditingController _nameController = TextEditingController();
  String _selectedType = "Type 1";
  Color _selectedColor = Colors.purple;
  final List<Color> _colorOptions = [Colors.purple, Colors.red, Colors.green, Colors.blue, Colors.orange];

  // This boolean controls whether we show the normal list or the "jiggly" reorder handles
  bool _isReordering = false;

  // This popup appears when you long-press a card
  void _showOptionsDialog(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Options: ${trackers[index].name}"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text("Edit Details"),
              onTap: () {
                Navigator.pop(context);
                _showAddDialog(isEdit: true, index: index);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text("Delete", style: TextStyle(color: Colors.red)),
              onTap: () {
                setState(() => trackers.removeAt(index));
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.reorder),
              title: const Text("Reorder"),
              onTap: () {
                setState(() {
                  // Save a copy of the current list so we can undo changes if needed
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
      _selectedColor = Colors.purple;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        // StatefulBuilder allows the dialog to refresh its own UI (like color dots) 
        // without rebuilding the entire main screen behind it
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEdit ? "Edit Tracker" : "Add New Tracker"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: _nameController, decoration: const InputDecoration(labelText: "Tracker Name")),
              
              // We use 'value' here because 'initialValue' doesn't exist for this specific dropdown widget
              DropdownButtonFormField<String>(
                value: _selectedType, 
                items: ["Type 1", "Type 2"].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                // setDialogState tells the dialog to redraw so the dropdown text actually changes
                onChanged: (val) => setDialogState(() => _selectedType = val!),
              ),

              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _colorOptions.map((c) => GestureDetector(
                  onTap: () => setDialogState(() => _selectedColor = c),
                  child: CircleAvatar(
                    // If this dot is the selected color, give it a white background for a border effect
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
      appBar: AppBar(
        title: const Text("Trackers"), 
        backgroundColor: Colors.black,
        actions: [
          // These buttons only appear when you are in the middle of reordering
          if (_isReordering) ...[
            IconButton(
              icon: const Icon(Icons.close, color: Colors.red),
              onPressed: () {
                setState(() {
                  // Restore the list from our backup and exit reorder mode
                  trackers = List.from(_backupTrackers);
                  _isReordering = false;
                });
              },
            ),
            IconButton(
              icon: const Icon(Icons.check, color: Colors.green),
              // Just exit reorder mode and keep the new positions
              onPressed: () => setState(() => _isReordering = false),
            ),
          ]
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Expanded(
              child: ReorderableListView(
                // This stops Flutter from adding its own drag handles so we can use our own
                buildDefaultDragHandles: false,
                // This is the logic that swaps the items in our list when you drop a card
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
                      // Keys are mandatory in reorderable lists so Flutter can track which card is which
                      key: ValueKey(trackers[index].name),
                      onLongPress: _isReordering ? null : () => _showOptionsDialog(index),
                      onTap: _isReordering ? null : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => TrackerDetailPage(tracker: trackers[index])),
                        );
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
                          
                          // Here we switch between the "Add" button and the drag handle
                          trailing: _isReordering 
                            ? ReorderableDragStartListener(
                                index: index,
                                child: const Icon(Icons.drag_handle, color: Colors.white),
                              ) 
                            : IconButton(
                                icon: const Icon(Icons.add, color: Colors.white),
                                onPressed: () => print("Plus clicked"),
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
                backgroundColor: const Color(0xFFD1CCFF),
                onPressed: () => _showAddDialog(),
                child: const Icon(Icons.add, color: Colors.black),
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

  Tracker({required this.name, required this.type, required this.color});
}

class TrackerDetailPage extends StatelessWidget {
  final Tracker tracker;

  const TrackerDetailPage({super.key, required this.tracker});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(tracker.name),
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context), // Go back to main
        ),
      ),
      body: Center(
        child: Text(
          tracker.type == "Type 1" ? "1" : "2",
          style: const TextStyle(fontSize: 100, color: Colors.white),
        ),
      ),
    );
  }
}