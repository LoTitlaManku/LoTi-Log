
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'package:flutter/foundation.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'tracker_page_main.dart';
import 'settings_page_main.dart';
import 'calendar_page_main.dart';
import 'themes.dart';

// If crashing run:
// flutter clean
// flutter pub get
// If still doesn't work:
// flutter run -d windows -v


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();

  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    await windowManager.ensureInitialized();
    WindowOptions windowOptions = const WindowOptions(
      size: Size(410, 844),
      center: true,
      title: "Loti Log",
    );
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  runApp(const LotiApp());
}

class LotiApp extends StatelessWidget {
  const LotiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(primaryColor: AppColors.accentPurple),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  var _currentIndex = 0;

  // List of pages to display
  final _pages = [
    const TrackerPage(),
    const CalendarPage(),
    const SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        backgroundColor: Colors.black,
        selectedItemColor: AppColors.accentPurple,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: [
          // Tracker Page
          BottomNavigationBarItem(
            icon: Icon(Icons.format_list_bulleted),
            label: "Trackers"
          ),
          // Calendar Page
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: "Calendar"
          ),
          // Setting Page
          BottomNavigationBarItem(
            icon: Icon(Icons.settings), 
            label: "Settings"
          ),
        ],
      ),
    );
  }
}