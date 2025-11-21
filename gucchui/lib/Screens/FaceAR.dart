import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'dart:typed_data';
import 'dart:typed_data' show BytesBuilder;
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceARScreen extends StatefulWidget {
  const FaceARScreen({Key? key}) : super(key: key);
  @override
  State<FaceARScreen> createState() => _FaceARScreenState();
}

class _FaceARScreenState extends State<FaceARScreen> {
  CameraController? _controller;
  late final FaceDetector _detector;
  List<Face> _faces = [];
  bool _busy = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _detector = FaceDetector(options: FaceDetectorOptions(enableContours: true, enableClassification: true));
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cams = await availableCameras();
    final front = cams.firstWhere((c) => c.lensDirection == CameraLensDirection.front, orElse: () => cams.first);
    _controller = CameraController(front, ResolutionPreset.medium, enableAudio: false);
    await _controller!.initialize();
    await _controller!.startImageStream(_processImage);
    setState(() {});
  }

  Future<void> _processImage(CameraImage img) async {
    if (_busy) return; _busy = true;
    try {
      final bytes = _concatenatePlanes(img.planes);
      final inputImage = InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: Size(img.width.toDouble(), img.height.toDouble()),
          rotation: InputImageRotation.rotation0deg,
          format: InputImageFormat.nv21,
          bytesPerRow: img.planes.first.bytesPerRow,
        ),
      );
      final faces = await _detector.processImage(inputImage);
      setState(() { _faces = faces; });
    } catch (_) {}
    _busy = false;
  }

  Uint8List _concatenatePlanes(List<Plane> planes) {
    final bytesBuilder = BytesBuilder();
    for (final plane in planes) { bytesBuilder.add(plane.bytes); }
    return bytesBuilder.toBytes();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller?.dispose();
    _detector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AR Face Filters')),
      body: _controller == null || !_controller!.value.isInitialized
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              fit: StackFit.expand,
              children: [
                CameraPreview(_controller!),
                CustomPaint(painter: _FacePainter(_faces)),
              ],
            ),
    );
  }
}

class _FacePainter extends CustomPainter {
  final List<Face> faces;
  _FacePainter(this.faces);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.greenAccent.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (final f in faces) {
      final rect = f.boundingBox;
      canvas.drawRect(rect, paint);
      final center = Offset(rect.center.dx, rect.top + rect.height * 0.25);
      final glasses = Path()
        ..addOval(Rect.fromCircle(center: center.translate(-rect.width * 0.2, 0), radius: rect.width * 0.15))
        ..addOval(Rect.fromCircle(center: center.translate(rect.width * 0.2, 0), radius: rect.width * 0.15));
      canvas.drawPath(glasses, Paint()..color = Colors.blueAccent.withOpacity(0.3));
    }
  }
  @override
  bool shouldRepaint(covariant _FacePainter oldDelegate) => true;
}
