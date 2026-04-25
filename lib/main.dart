import 'package:flutter/material.dart';

void main() => runApp(const TrackerApp());

class TrackerApp extends StatelessWidget {
  const TrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(title: const Text("Trackers"), backgroundColor: Colors.black),
        body: Center(
          child: ElevatedButton(
            onPressed: () {
              // This is where you'll call your popup logic later!
              print("Plus button pressed!");
            },
            child: const Text("+"),
          ),
        ),
      ),
    );
  }
}