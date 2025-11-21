// screens/media_view_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'dart:async';

class MediaViewScreen extends StatefulWidget {
  final String filePath;
  final String messageType; // 'snap_placeholder' or 'image_placeholder'
  final VoidCallback onViewed; // Call this when the media is considered "viewed"

  const MediaViewScreen({
    Key? key,
    required this.filePath,
    required this.messageType,
    required this.onViewed,
  }) : super(key: key);

  @override
  State<MediaViewScreen> createState() => _MediaViewScreenState();
}

class _MediaViewScreenState extends State<MediaViewScreen> {
  Timer? _snapTimer;

  @override
  void initState() {
    super.initState();
    widget.onViewed(); // Mark as viewed as soon as it's displayed

    if (widget.messageType == 'snap_placeholder') {
      _snapTimer = Timer(const Duration(seconds: 5), () { // Snapchat shows for a few seconds
        if (mounted) {
          Navigator.pop(context);
        }
      });
    }
  }

  @override
  void dispose() {
    _snapTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: Image.file(
              File(widget.filePath),
              fit: BoxFit.contain, // Or BoxFit.cover depending on desired effect
              errorBuilder: (context, error, stackTrace) {
                return Center(child: Text("Error loading image", style: TextStyle(color: Colors.white)));
              },
            ),
          ),
          Positioned(
            top: 40.0,
            left: 10.0,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          if (widget.messageType == 'snap_placeholder')
            Positioned(
              top: 40.0,
              right: 10.0,
              child: Text(
                "Closing in a few seconds...",
                style: TextStyle(color: Colors.white.withOpacity(0.7)),
              ),
            ),
        ],
      ),
    );
  }
}
