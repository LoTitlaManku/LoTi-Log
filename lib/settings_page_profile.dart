
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';



class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController _usernameController = TextEditingController(text: "Guest");
  final FocusNode _usernameFocusNode = FocusNode();
  bool _isRickrolling = false;

  File? _profileImage;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _loadStoredImage();

    // Add listener to detect when focus is lost on the username field
    _usernameFocusNode.addListener(() {
      if (!_usernameFocusNode.hasFocus) {
        _saveProfile();
      }
    });
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final String? profileJson = prefs.getString('user_profile');
    if (profileJson != null) {
      final profile = UserProfile.fromMap(jsonDecode(profileJson));
      _usernameController.text = profile.username;
    }
  }

  Future<void> _saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final profile = UserProfile(username: _usernameController.text);
    await prefs.setString('user_profile', jsonEncode(profile.toMap()));

    // Show "Saved" popup
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile saved!"), duration: Duration(seconds: 1)),
      );
    }
  }

  Future<void> _loadStoredImage() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/profile.png');
    if (await file.exists()) {
      setState(() => _profileImage = file);
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final dir = await getApplicationDocumentsDirectory();
      final newFile = File('${dir.path}/profile.png');

      if (await newFile.exists()) {
        await newFile.delete();
        await FileImage(newFile).evict();
      }
      
      await File(pickedFile.path).copy(newFile.path);

      setState(() {
        _profileImage = newFile;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: Colors.black,
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Image Picker
                Center(
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 80,
                      backgroundColor: Colors.grey[800],
                      backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                      child: _profileImage == null 
                        ? const Icon(Icons.camera_alt, size: 40, color: Colors.white)
                        : null,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Username change
                const Text("Username", style: TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 8),
                TextField(
                  controller: _usernameController,
                  focusNode: _usernameFocusNode,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey[900],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    prefixIcon: const Icon(Icons.edit, color: Colors.grey, size: 20),
                  ),
                ),
                const SizedBox(height: 20),

                const Text("Email", style: TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 8),
                TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "whyareyoufillingthisin@useless.cow",
                    hintStyle: TextStyle(color: Colors.grey[600]),
                    filled: true,
                    fillColor: Colors.grey[900],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    prefixIcon: const Icon(Icons.edit, color: Colors.grey, size: 20),
                  ),
                ),

                const Spacer(),
                // Rickroll
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[900],
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () {
                      setState(() => _isRickrolling = true);
                      Future.delayed(const Duration(seconds: 5), () {
                        if (mounted) setState(() => _isRickrolling = false);
                      });
                    },
                    child: const Text("button", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),

          // THE RICKROLL OVERLAY
          if (_isRickrolling)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _isRickrolling = false),
                child: Container(
                  color: Colors.black,
                  child: Center(
                    child: Image.asset(
                      'assets/other/rickroll.gif',
                      fit: BoxFit.contain,
                      width: double.infinity,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}