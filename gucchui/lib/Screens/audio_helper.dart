// import 'package:permission_handler/permission_handler.dart';
// import 'package:record/record.dart';
//
// class AudioHelper {
//   static final Record _recorder = Record();
//
//   static Future<bool> requestPermission() async {
//     final status = await Permission.microphone.status;
//     if (!status.isGranted) {
//       final result = await Permission.microphone.request();
//       return result.isGranted;
//     }
//     return true;
//   }
//
//   static Future<void> startRecording(String path) async {
//     if (await requestPermission()) {
//       final isRecording = await _recorder.isRecording();
//       if (!isRecording) {
//         await _recorder.start(
//           encoder: AudioEncoder.aacLc,
//           path: path,
//         );
//       }
//     }
//   }
//
//   static Future<String?> stopRecording() async {
//     if (await _recorder.isRecording()) {
//       await _recorder.stop();
//       return null; // Optional: return the path you passed in
//     }
//     return null;
//   }
//
//   static Future<bool> isRecording() async {
//     return await _recorder.isRecording();
//   }
// }
