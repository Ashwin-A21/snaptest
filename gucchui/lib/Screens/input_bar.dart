// snap_input_bar.dart (Relevant modifications)
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'camera_preiew.dart';

class SnapInputBar extends StatefulWidget {
  // Pass the image path and type back
  final Function(String content, String type, {String? imagePath}) onSend;
  // late final List<CameraDescription> cameras; // If initializing cameras here

  const SnapInputBar({Key? key, required this.onSend}) : super(key: key);

  @override
  State<SnapInputBar> createState() => _SnapInputBarState();
}

class _SnapInputBarState extends State<SnapInputBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<CameraDescription> _cameras = []; // To store available cameras

  @override
  void initState() {
    super.initState();
    _initializeCameras();
  }

  Future<void> _initializeCameras() async {
    try {
      _cameras = await availableCameras();
    } on CameraException catch (e) {
      print('Error initializing cameras: ${e.code}\nError Message: ${e.description}');
    }
    if (mounted) setState(() {}); // Update state if cameras are found
  }


  void _handleSendText() {
    if (_controller.text.isNotEmpty) {
      widget.onSend(_controller.text.trim(), 'text');
      _controller.clear();
    }
  }

  Future<void> _openCamera() async {
    if (_cameras.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cameras not available.")),
      );
      print("No cameras available to open.");
      return;
    }
    final String? imagePath = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => CameraPreviewScreen(cameras: _cameras),
      ),
    );

    if (imagePath != null) {
      widget.onSend("Tap to view Snap", "snap_placeholder", imagePath: imagePath);
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        widget.onSend("Tap to view Image", "image_placeholder", imagePath: image.path);
      }
    } catch (e) {
      print("Error picking image: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error picking image: $e")),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(top: BorderSide(color: Colors.grey[300]!, width: 0.5)),
      ),
      child: Row(
        children: <Widget>[
          IconButton(
            icon: Icon(Icons.camera_alt_outlined, color: Colors.grey[700]),
            onPressed: _cameras.isNotEmpty ? _openCamera : null, // Disable if no cameras
          ),
          IconButton(
            icon: Icon(Icons.image_outlined, color: Colors.grey[700]),
            onPressed: _pickImageFromGallery,
          ),
          Expanded( /* ... TextField ... */
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(24.0),
              ),
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                decoration: const InputDecoration(
                  hintText: 'Send a chat...',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 10.0),
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _handleSendText(),
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.send_rounded, color: Theme.of(context).primaryColor),
            onPressed: _handleSendText,
          ),
        ],
      ),
    );
  }
}
