import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class VideoEditorService {
  Future<String> saveProjectManifest({
    required String videoPath,
    String? audioPath,
    required double startSec,
    required double endSec,
    required String overlayText,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/ar_studio_project_v0_1.json');

    final payload = {
      'studio': 'AR Khan Singer Studio',
      'website': 'https://arkhansingerstudio.com',
      'videoPath': videoPath,
      'audioPath': audioPath,
      'trimStartSec': startSec,
      'trimEndSec': endSec,
      'overlayText': overlayText,
      'savedAt': DateTime.now().toIso8601String(),
    };

    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(payload));
    return file.path;
  }
}
