// screens/camera_preview_screen.dart

import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p; // Use an alias to avoid conflict

class CameraPreviewScreen extends StatefulWidget {
  final List<CameraDescription> cameras;

  const CameraPreviewScreen({Key? key, required this.cameras}) : super(key: key);

  @override
  State<CameraPreviewScreen> createState() => _CameraPreviewScreenState();
}

class _CameraPreviewScreenState extends State<CameraPreviewScreen> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  int _selectedCameraIndex = 0; // Default to the first camera (usually back)
  bool _isTakingPicture = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    // Ensure cameras list is not empty
    if (widget.cameras.isEmpty) {
      print("No cameras found!");
      // Optionally navigate back or show an error
      if (mounted) Navigator.pop(context);
      return;
    }
    _controller = CameraController(
      widget.cameras[_selectedCameraIndex],
      ResolutionPreset.high, // Or .medium for smaller file sizes
      enableAudio: false, // Set to true if you want to record videos with audio
    );
    _initializeControllerFuture = _controller.initialize();
    if (mounted) setState(() {}); // To rebuild once future is set
  }

  void _toggleCamera() {
    if (widget.cameras.length > 1) {
      _selectedCameraIndex = (_selectedCameraIndex + 1) % widget.cameras.length;
      _initializeCamera(); // Re-initialize with the new camera
    }
  }

  Future<void> _takePicture() async {
    if (!_controller.value.isInitialized || _controller.value.isTakingPicture) {
      return;
    }
    setState(() => _isTakingPicture = true);
    try {
      await _initializeControllerFuture; // Ensure controller is initialized

      final Directory extDir = await getApplicationDocumentsDirectory();
      final String dirPath = '${extDir.path}/Pictures/flutter_chat';
      await Directory(dirPath).create(recursive: true);
      final String filePath = '$dirPath/${DateTime.now().millisecondsSinceEpoch}.jpg';

      XFile imageFile = await _controller.takePicture();
      // Optionally save to gallery or just pass the path back
      // For now, we just pass the path of the temp file taken by camera.
      // If you want to move it: await imageFile.saveTo(filePath);

      if (mounted) {
        Navigator.pop(context, imageFile.path); // Return the path of the captured image
      }
    } catch (e) {
      print("Error taking picture: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error taking picture: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _isTakingPicture = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            if (_controller.value.hasError) {
              return Center(child: Text("Error initializing camera: ${_controller.value.errorDescription}", style: TextStyle(color: Colors.white)));
            }
            // If the Future is complete, display the preview.
            return Stack(
              children: <Widget>[
                Positioned.fill(
                  child: AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: CameraPreview(_controller),
                  ),
                ),
                Positioned( // Capture Button
                  bottom: 30.0,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: InkWell(
                      onTap: _isTakingPicture ? null : _takePicture,
                      child: Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _isTakingPicture ? Colors.grey : Colors.white,
                            border: Border.all(color: Colors.grey, width: 3)
                        ),
                        child: _isTakingPicture ? Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white), strokeWidth: 2,),
                        ) : null,
                      ),
                    ),
                  ),
                ),
                Positioned( // Toggle Camera Button
                  top: 40.0,
                  right: 20.0,
                  child: IconButton(
                    icon: const Icon(Icons.flip_camera_ios_outlined, color: Colors.white, size: 30),
                    onPressed: _isTakingPicture ? null : _toggleCamera,
                  ),
                ),
                Positioned( // Close Button
                  top: 40.0,
                  left: 20.0,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white, size: 30),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            );
          } else {
            // Otherwise, display a loading indicator.
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }
}
