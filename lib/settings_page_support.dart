
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  // Helper to open the GitHub link
  Future<void> _launchURL() async {
    final Uri url = Uri.parse('https://github.com/LoTitlaManku/LoTi-Log/issues');
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Support", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          const Spacer(),
          Center(
            child: Image.asset(
              'assets/other/no_connection.gif', 
              width: 250,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "No internet connection",
            style: TextStyle(
              fontSize: 18, 
              color: Colors.grey, 
              fontFamily: 'sans-serif'
            ),
          ),
          const Spacer(),
          // The tiny GitHub link at the bottom
          Padding(
            padding: const EdgeInsets.only(bottom: 20.0),
            child: GestureDetector(
              onTap: _launchURL,
              child: const Text(
                "actually, click here to raise an issue on GitHub",
                style: TextStyle(
                  fontSize: 10, 
                  color: Colors.grey, 
                  decoration: TextDecoration.underline
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}