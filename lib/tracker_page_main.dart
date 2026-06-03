
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:window_manager/window_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'themes.dart';
import 'models.dart';
import 'tracker_page_datelist.dart';
import 'tracker_page_daterange.dart';
import 'tracker_page_multi_datelist.dart';
import 'tracker_page_multi_daterange.dart';
import 'signals.dart';
import 'notifications.dart';

// #########################################################################################

class TrackerPage extends StatefulWidget {
  const TrackerPage({super.key});

  @override
  State<TrackerPage> createState() => _TrackerPageState();
}

class _TrackerPageState extends State<TrackerPage> {
  List<Tracker> trackers = [Tracker(name: "Example Tracker", type: "Date list", displayOnCalendar: true, color: AppColors.brightPurple)];
  List<Tracker> _backupTrackers = [];

  String _selectedType = "Date list";
  Color _selectedColor = AppColors.brightPurple;
  bool _selectedDisplayOnCalendar = true;
  bool _selectedNotifications = false;

  final TextEditingController _nameController = TextEditingController();
  final List<Color> _colorOptions = [AppColors.brightPurple, Colors.red, Colors.green, Colors.blue, Colors.orange];

  bool _isReordering = false;

  @override
  void initState() {
    super.initState();
    _initNotifications();
    trackerRefreshSignal.addListener(_loadData);
    _loadData();
  }

  Future<void> _initNotifications() async {
    await NotificationService().init();
  }

  // Saves data
  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> mapList = trackers.map((t) => t.toMap()).toList();
    String encodedData = jsonEncode(mapList);
    trackerRefreshSignal.value++;
    await prefs.setString('tracker_list', encodedData);
  }

  // Loads data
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

  // Helper function to navigate to the correct detail page based on tracker type
  void _navigateToDetail(Tracker tracker, bool openAddDialog) {
    Widget detailPage;
    
    if (tracker.type == "Date range") {
      detailPage = DateRangeDetailPage(
        tracker: tracker,
        onUpdate: () => _saveData(),
        openAddDialog: openAddDialog,
      );
    } else if (tracker.type == "Multi-Item Date List") {
      detailPage = MultiDateListDetailPage(
        tracker: tracker, 
        onUpdate: () => _saveData(), 
        openAddDialog: openAddDialog
      );
    } else if (tracker.type == "Multi-Item Date Range") {
      detailPage = MultiDateRangeDetailPage(
        tracker: tracker, 
        onUpdate: () => _saveData(), 
        openAddDialog: openAddDialog
      );
    } else { // "Date list" for now
      detailPage = DateListDetailPage(
        tracker: tracker,
        onUpdate: () => _saveData(),
        openAddDialog: openAddDialog,
      );
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => detailPage),
    ).then((_) => setState(() {}));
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
                if (trackers[index].notifications == true) {
                  var notificationService = NotificationService();
                  notificationService.cancelNotification(trackers[index].hashCode);
                }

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
    var selectedNotificationFrequency = "Daily";
    var selectedNotificationTime = const TimeOfDay(hour: 9, minute: 0);
    var selectedNotificationDate = DateTime.now();

    // If editing, fill the controllers with the existing data
    if (isEdit && index != null) {
      _nameController.text = trackers[index].name;
      _selectedType = trackers[index].type;
      _selectedColor = trackers[index].color;
      _selectedDisplayOnCalendar = trackers[index].displayOnCalendar;
      _selectedNotifications = trackers[index].notifications;

      if (trackers[index].notificationFrequency != null) {
        selectedNotificationFrequency = trackers[index].notificationFrequency!;
      }
      if (trackers[index].notificationHour != null && trackers[index].notificationMinute != null) {
        selectedNotificationTime = TimeOfDay(hour: trackers[index].notificationHour!, minute: trackers[index].notificationMinute!);
      }
      if (trackers[index].notificationDate != null) {
        selectedNotificationDate = trackers[index].notificationDate!;
      }
    } else {
      _nameController.clear();
      _selectedType = "Date list";
      _selectedColor = AppColors.brightPurple;
      _selectedDisplayOnCalendar = true;
      _selectedNotifications = false;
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
              TextField(
                controller: _nameController, 
                decoration: InputDecoration(
                  hintText: "Name*", 
                  hintStyle: AppTextStyles.midHint()
                )
              ),
              
              // Type dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedType, 
                items: ["Date list", "Date range", "Multi-Item Date List", "Multi-Item Date Range"].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (val) => setDialogState(() => _selectedType = val!),
              ),

              // DisplayOnCalendar selection
              const SizedBox(height: 5),
              Padding(
                padding: EdgeInsets.zero,
                child: Row(
                  children: [
                    const Text("Show on Calendar", style: TextStyle(fontSize: 15, fontFamily: "Inter")),
                    const Spacer(),
                    Transform.scale(
                      scale: 0.8,
                      child: Switch(
                        value: _selectedDisplayOnCalendar,
                        onChanged: (bool value) {
                          setDialogState(() {
                            _selectedDisplayOnCalendar = value;
                          });
                          setState(() {
                            _selectedDisplayOnCalendar = value;
                          });
                        },                       
                       activeTrackColor: AppColors.faintPurple,
                      ),
                    ),
                  ],
                ),
              ),

              // Notification settings
              if (_selectedType == "Date list") ...[
                // Show notification toggle
                Padding(
                  padding: EdgeInsets.zero,
                  child: Row(
                    children: [
                      const Text("Toggle notifications", style: TextStyle(fontSize: 15, fontFamily: "Inter")),
                      const Spacer(),
                      Transform.scale(
                        scale: 0.8,
                        child: Switch(
                          value: _selectedNotifications,
                          onChanged: (bool value) async {
                            if (value) {
                              var notificationService = NotificationService();
                              await notificationService.requestPermissions();
                            }
                            setDialogState(() {
                              _selectedNotifications = value;
                            });
                            setState(() {
                              _selectedNotifications = value;
                            });
                          },                       
                        activeTrackColor: AppColors.faintPurple,
                        ),
                      ),
                    ],
                  ),
                ),
                // Show details of toggled on
                if (_selectedNotifications) ...[
                  Container(
                    margin: const EdgeInsets.only(top: 8, bottom: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Start date:", style: AppTextStyles.subOne()),
                            // Date picker button
                            TextButton(
                              onPressed: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: selectedNotificationDate,
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime.now(),
                                );
                                if (picked != null) setDialogState(() => selectedNotificationDate = picked);
                              },
                              child: Text(
                                "${selectedNotificationDate.day}/${selectedNotificationDate.month}/${selectedNotificationDate.year}", 
                                style: AppTextStyles.dateOne(),
                                ),
                            ),
                          ]
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Repeat choice
                            Text("Repeat", style: AppTextStyles.subOne()),
                            DropdownButton<String>(
                              value: selectedNotificationFrequency,
                              underline: const SizedBox.shrink(),
                              alignment: Alignment.center,
                              items: ["Daily", "Weekly", "Monthly"].map((f) => DropdownMenuItem(
                                value: f, 
                                child: Text(f.toLowerCase(), style: AppTextStyles.subOne())
                              )).toList(),
                              onChanged: (val) => setDialogState(() => selectedNotificationFrequency = val!),
                            ),
                            // Time choice
                            Text("at", style: AppTextStyles.subOne()),                            
                            TextButton(
                              onPressed: () async {
                                var picked = await showTimePicker(context: context, initialTime: selectedNotificationTime);
                                if (picked != null) setDialogState(() => selectedNotificationTime = picked);
                              },
                              child: Text(selectedNotificationTime.format(context), style: AppTextStyles.dateOne()),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],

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
          // Action buttons
          actions: [
            // Cancel button
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            // Save button
            ElevatedButton(
              onPressed: () async {
                var name = _nameController.text.trim();
                if (name.isEmpty) return;

                var notificationService = NotificationService();

                setState(() {
                  if (isEdit && index != null) {
                    var existingEntries = trackers[index].entries;
                    trackers[index] = Tracker(
                      name: name, 
                      type: _selectedType, 
                      displayOnCalendar: _selectedDisplayOnCalendar,
                      color: _selectedColor,
                      notifications: _selectedNotifications,
                      notificationFrequency: _selectedNotifications ? selectedNotificationFrequency : null,
                      notificationHour: _selectedNotifications ? selectedNotificationTime.hour : null,
                      notificationMinute: _selectedNotifications ? selectedNotificationTime.minute : null,
                      entries: existingEntries,
                    );
                    notificationService.cancelNotification(trackers[index].hashCode);
                  } else {
                    trackers.add(Tracker(
                      name: name, 
                      type: _selectedType, 
                      displayOnCalendar: _selectedDisplayOnCalendar, 
                      color: _selectedColor,
                      notifications: _selectedNotifications,
                      notificationFrequency: _selectedNotifications ? selectedNotificationFrequency : null,
                      notificationHour: _selectedNotifications ? selectedNotificationTime.hour : null,
                      notificationMinute: _selectedNotifications ? selectedNotificationTime.minute : null,
                    ));
                  }
                });
                _saveData();

                // Setup new notification
                var trackerToSchedule = isEdit ? trackers[index!] : trackers.last;
                if (trackerToSchedule.notifications && trackerToSchedule.notificationHour != null) {
                  await notificationService.scheduleRepeatingNotification(
                    id: trackerToSchedule.hashCode, 
                    title: "LoTi Reminder:",
                    body: "You haven't updated $name yet $selectedNotificationFrequency",
                    hour: trackerToSchedule.notificationHour!,
                    minute: trackerToSchedule.notificationMinute!,
                    frequency: trackerToSchedule.notificationFrequency!,
                  );
                }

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
                      onTap: _isReordering ? null : () => _navigateToDetail(trackers[index], false),

                      // Tracker card ui builder
                      child: Card(
                        color: trackers[index].color,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        child: ListTile(
                          // Type icon
                          leading: CircleAvatar(
                            backgroundColor: Colors.white24,
                            child: SvgPicture.asset(
                              trackers[index].type == "Date list" 
                                  ? 'assets/icons/calendar_v2.svg' // list
                                  : (trackers[index].type == "Multi-Item Date List"
                                      ? 'assets/icons/list_v2.svg' // multi-list
                                      : (trackers[index].type == "Multi-Item Date Range"
                                          ? 'assets/icons/range_list_v2.svg' // multi-range
                                          : 'assets/icons/range_v2.svg')), // range
                              width: 20,
                              height: 20,
                              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                            ),
                          ),

                          // Name and type subtitle
                          title: Text(trackers[index].name, style: const TextStyle(color: Colors.white)),
                          subtitle: Text(trackers[index].type, style: const TextStyle(color: Colors.white70)),

                          // Add entry button or drag handle
                          trailing: _isReordering 
                            ? ReorderableDragStartListener(
                                index: index,
                                child: const Icon(Icons.drag_handle, color: Colors.white),
                              ) 
                            : IconButton(
                                icon: const Icon(Icons.add, color: Colors.white),
                                onPressed: () => _navigateToDetail(trackers[index], true),
                              ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Main add button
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
