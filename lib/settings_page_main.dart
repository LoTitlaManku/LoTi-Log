
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import 'settings_page_profile.dart';
import 'settings_page_support.dart';
import 'models.dart';
import 'signals.dart';
import 'themes.dart';


class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _displayName = "Loading...";
  File? _profileImage;
  int _imageVersion = 0;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _loadStoredImage();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final String? profileJson = prefs.getString('user_profile');
    
    if (profileJson != null) {
      final Map<String, dynamic> map = jsonDecode(profileJson);
      final profile = UserProfile.fromMap(map);
      setState(() => _displayName = profile.username);
    } else {
      setState(() => _displayName = "Guest");
    }
  }

  Future<void> _loadStoredImage() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/profile.png');
    
    if (await file.exists()) {
      await FileImage(file).evict(); 
      setState(() {_profileImage = file; _imageVersion++; });
    }
  }

  Future<void> _exportData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
            
      final Map<String, dynamic> allUserData = {};
      final Set<String> keys = prefs.getKeys();
      
      for (String key in keys) {
        final value = prefs.get(key);
        if (value is String) {
          try {
            allUserData[key] = jsonDecode(value);
          } catch (e) {
            allUserData[key] = value;
          }
        } else {
          allUserData[key] = value;
        }
      }

      final Map<String, dynamic> exportMap = {
        "metadata": {
          "export_date": DateTime.now().toIso8601String(),
          "app_version": "v0.1a (Alpha)",
        },
        "data": allUserData,
      };

      final String jsonString = const JsonEncoder.withIndent('  ').convert(exportMap);
      final Uint8List bytes = utf8.encode(jsonString);

      String? outputPath = await FilePicker.saveFile(
        dialogTitle: 'Export data as JSON',
        fileName: 'data.json',
        type: FileType.custom,
        allowedExtensions: ['json'],
        bytes: bytes,
      );

      if (outputPath != null && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
        final File file = File(outputPath);
        await file.writeAsString(jsonString);
      }

      if (mounted && outputPath != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("All data exported successfully!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Export failed: $e")),
        );
      }
    }
  }

  Future<void> _importData() async {
    try {
      // Pick the file
      FilePickerResult? result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null && result.files.single.path != null) {
        bool confirm = await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.grey[900],
            title: const Text("Import Data?", style: TextStyle(color: Colors.white)),
            content: const Text(
              "This will overwrite your current profile and tracker data. Are you sure?",
              style: TextStyle(color: Colors.grey),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Import", style: TextStyle(color: Colors.redAccent)),
              ),
            ],
          ),
        ) ?? false;

        if (!confirm) return;

        // Read and parse the file
        final file = File(result.files.single.path!);
        final String content = await file.readAsString();
        final Map<String, dynamic> importedData = jsonDecode(content);

        final prefs = await SharedPreferences.getInstance();
        
        if (importedData.containsKey('data')) {
          Map<String, dynamic> data = importedData['data'];
          
          for (var entry in data.entries) {
            if (entry.value is String) {
              await prefs.setString(entry.key, entry.value);
            } else {
              // If it was an object (like user_profile), re-encode it to string
              await prefs.setString(entry.key, jsonEncode(entry.value));
            }
          }

          // Refresh the UI
          trackerRefreshSignal.value++;
          _loadProfile();
          _loadStoredImage();

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Data imported and synced!")),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Import failed: $e")),
        );
      }
    }
  }

  Future<void> _deleteAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    final dir = await getApplicationDocumentsDirectory();
    if (await dir.exists()) {
      final List<FileSystemEntity> entities = await dir.list().toList();
      for (final entity in entities) {
        await entity.delete(recursive: true);
      }
    }

    PaintingBinding.instance.imageCache.clear();

    setState(() {
      _displayName = "Guest";
      _profileImage = null;
    });

    trackerRefreshSignal.value++;
    _loadProfile();
    _loadStoredImage();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All data deleted!")),
      );
    }
  }

  Future<void> _launchDonation() async {
    final Uri url = Uri.parse('https://ko-fi.com/lotitlamanku');
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        throw Exception('Could not launch $url');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Could not open link: $e")),
        );
      }
    }
  }

  // Clickable Profile Widget
  Widget _buildProfileCard(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context, 
          MaterialPageRoute(builder: (context) => const ProfilePage())
        ).then((_) {
          _loadProfile();
          _loadStoredImage();
        });
      },

      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(12),
        ),

        child: Row(
          children: [
            // Profile icon
            CircleAvatar(
              key: ValueKey(_imageVersion),
              radius: 25,
              backgroundColor: AppColors.accentPurple,
              backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
              child: _profileImage == null 
                ? const Icon(Icons.person, size: 20, color: Colors.white)
                : null,
            ),

            // User info
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_displayName, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                Text("OCD User", style: TextStyle(fontSize: 14, color: Colors.grey)),
              ],
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  // Section Label
  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.1),
      ),
    );
  }

  // Setting Row
  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? AppColors.faintPurple),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  void _confirmClearAll(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text("Delete All Data?", style: TextStyle(color: Colors.white)),
        content: const Text("This will permanently delete all your trackers and entries. This cannot be undone.", 
          style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              _deleteAllData();
              Navigator.pop(context);
            },
            child: const Text("Delete All", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: Colors.black,
        elevation: 0,
      ),

      body: Column(children: [
        Expanded(child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            // ---  Profile Section  ---
            _buildProfileCard(context),
            const SizedBox(height: 32),

            // ---  Tracker Management Section  ---
            _buildSectionLabel("Manage Data"),
            // Import data
            _buildSettingsTile(
              icon: Icons.file_upload_outlined,
              title: "Import Data",
              onTap: _importData,
            ),
            // Export data
            _buildSettingsTile(
              icon: Icons.file_download_outlined,
              title: "Export Data",
              onTap: _exportData,
            ),
            // Delete all data
            _buildSettingsTile(
              icon: Icons.delete_sweep_outlined,
              title: "Delete All Data",
              iconColor: Colors.redAccent,
              onTap: () => _confirmClearAll(context),
            ),
            const SizedBox(height: 24),

            // --- General  ---
            _buildSectionLabel("General"),
            _buildSettingsTile(icon: Icons.hourglass_empty, title: "Maybe coming soon...", onTap: () {}),
            _buildSettingsTile(
              icon: Icons.help_outline, 
              title: "Support", 
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SupportPage()),
                );
              },
            ),
            _buildSettingsTile(
              icon: Icons.favorite_outline,
              title: "Donate (Buy me a KB of RAM!)", 
              onTap: _launchDonation,
            ),

          ])),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
          child: Text("Loti Log - v0.1a (Alpha)", style: TextStyle(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center),
        ),
      ]),
    );
  }
}