import 'dart:io';

import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfStorageService {
  static Future<void> savePdf(
    pw.Document pdf,
    String reportName,
  ) async {
    // Generate filename
    final now = DateTime.now();

    final fileName =
        "${reportName}_${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}.pdf";

    // Create a temporary file
    final tempDir = await getTemporaryDirectory();

    final tempFile = File("${tempDir.path}/$fileName");

    await tempFile.writeAsBytes(await pdf.save());

    // Show Android Save dialog
    final params = SaveFileDialogParams(
      sourceFilePath: tempFile.path,
      fileName: fileName,
    );

    final savedPath = await FlutterFileDialog.saveFile(params: params);

    if (savedPath != null) {
        print("Saved to: $savedPath");
    }
  }
}