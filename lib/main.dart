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
  List<Tracker> trackers = [Tracker(name: "Example Tracker", type: "Type 1", color: Colors.purple)];

  final TextEditingController _nameController = TextEditingController();
  String _selectedType = "Type 1";
  Color _selectedColor = Colors.purple;
  final List<Color> _colorOptions = [Colors.red, Colors.green, Colors.blue, Colors.orange];

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("Add New Tracker"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // TextField for Name
              TextField(controller: _nameController, decoration: const InputDecoration(labelText: "Tracker Name")),
              
              // Dropdown for Type
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                items: ["Type 1", "Type 2"].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (val) => setState(() => _selectedType = val!),
              ),
              
              const SizedBox(height: 10),
              
              // Row of Color Circles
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
                // Validation for empty name and duplicates
                String name = _nameController.text.trim();
                bool isDuplicate = trackers.any((t) => t.name.toLowerCase() == name.toLowerCase());

                if (name.isEmpty) {
                  print("Error: Name cannot be empty");
                } else if (isDuplicate) {
                  print("Error: Tracker already exists");
                } else {
                  setState(() {
                    trackers.add(Tracker(name: name, type: _selectedType, color: _selectedColor));
                  });
                  _nameController.clear();
                  Navigator.pop(context);
                }
              },
              child: const Text("Add"),
            ),
          ],
        ),
      ),
    );
  }

  bool _isReordering = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text("Trackers"), backgroundColor: Colors.black),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: trackers.length,
                itemBuilder: (context, index) {
                  final tracker = trackers[index];
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => TrackerDetailPage(tracker: tracker)),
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
                        trailing: IconButton(
                          icon: const Icon(Icons.add, color: Colors.white),
                          onPressed: () {
                            print("Button clicked for tracker: ${trackers[index].name}");
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            FloatingActionButton(
              backgroundColor: const Color(0xFFD1CCFF),
              onPressed: _showAddDialog,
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