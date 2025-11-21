import 'dart:io';
import 'package:path_provider/path_provider.dart';

class StorageService {
  static Future<String> getLocalPath() async {
    final dir = await getApplicationDocumentsDirectory();
    return dir.path;
  }

  static Future<File> saveFile(String name, List<int> bytes) async {
    final path = await getLocalPath();
    final file = File('$path/$name');
    return file.writeAsBytes(bytes);
  }
}
