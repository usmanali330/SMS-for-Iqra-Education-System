import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import '../database/database_helper.dart';

class PdfSaveResult {
  final String fileName;
  final String filePath;

  const PdfSaveResult({required this.fileName, required this.filePath});

  String get folderPath => p.dirname(filePath);
}

class PdfOutputService {
  const PdfOutputService._();

  static Future<void> preview(
    Uint8List bytes,
    String fileName, {
    PdfPageFormat format = PdfPageFormat.a4,
  }) {
    return Printing.layoutPdf(
      format: format,
      name: fileName,
      onLayout: (_) async => bytes,
    );
  }

  static Future<PdfSaveResult?> download(
    Uint8List bytes,
    String fileName,
  ) async {
    final safeFileName = fileName.endsWith('.pdf') ? fileName : '$fileName.pdf';

    if (Platform.isWindows) {
      try {
        final exportDir = await DatabaseHelper().getExportDirectory();
        final dir = Directory(exportDir);
        if (!await dir.exists()) {
          await dir.create(recursive: true);
        }

        final fullPath = _uniquePath(p.join(exportDir, safeFileName));
        final file = File(fullPath);
        await file.writeAsBytes(bytes);
        return PdfSaveResult(
          fileName: p.basename(fullPath),
          filePath: fullPath,
        );
      } catch (e) {
        debugPrint('Error saving PDF to exports: $e');
        // Fallback to file picker if direct save fails
      }
    }

    final path = await FilePicker.platform.saveFile(
      dialogTitle: 'Save PDF',
      fileName: safeFileName,
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
      bytes: bytes,
    );
    if (path == null) return null;
    return PdfSaveResult(fileName: p.basename(path), filePath: path);
  }

  static Future<PdfSaveResult?> previewThenDownload(
    Uint8List bytes,
    String fileName,
  ) async {
    await preview(bytes, fileName);
    return download(bytes, fileName);
  }

  static Future<void> openFile(String filePath) async {
    if (Platform.isWindows) {
      await Process.start('explorer.exe', [filePath]);
      return;
    }
    await Process.start('open', [filePath]);
  }

  static Future<void> openFolder(String folderPath) async {
    if (Platform.isWindows) {
      await Process.start('explorer.exe', [folderPath]);
      return;
    }
    await Process.start('open', [folderPath]);
  }

  static void showSavedSnackBar(BuildContext context, PdfSaveResult result) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Saved PDF: ${result.filePath}'),
        duration: const Duration(seconds: 8),
        action: SnackBarAction(
          label: 'Open File',
          onPressed: () => openFile(result.filePath),
        ),
      ),
    );
  }

  static String _uniquePath(String desiredPath) {
    if (!File(desiredPath).existsSync()) return desiredPath;

    final dir = p.dirname(desiredPath);
    final base = p.basenameWithoutExtension(desiredPath);
    final ext = p.extension(desiredPath);
    var counter = 1;
    var candidate = p.join(dir, '${base}_$counter$ext');
    while (File(candidate).existsSync()) {
      counter++;
      candidate = p.join(dir, '${base}_$counter$ext');
    }
    return candidate;
  }
}
