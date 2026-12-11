import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

String _cell(String v) {
  final needsQuotes = v.contains(',') || v.contains('"') || v.contains('\n');
  final e = v.replaceAll('"', '""');
  return needsQuotes ? '"$e"' : e;
}

/// Builds the CSV text (header row first).
String buildCsv(List<String> header, List<List<String>> rows) =>
    [header, ...rows].map((r) => r.map(_cell).join(',')).join('\r\n');

/// Writes [rows] to a CSV in the temp folder and opens the share sheet, so the
/// user can save it to Files / Drive or send it on.
Future<void> shareCsv(
  String baseName,
  List<String> header,
  List<List<String>> rows,
) async {
  final dir = await getTemporaryDirectory();
  final stamp = DateTime.now()
      .toIso8601String()
      .substring(0, 16)
      .replaceAll(RegExp(r'[:T]'), '-');
  final file = File('${dir.path}/$baseName-$stamp.csv');
  // BOM so Excel reads UTF-8 names correctly.
  await file.writeAsString('\uFEFF${buildCsv(header, rows)}');
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: 'text/csv')],
      subject: baseName,
    ),
  );
}
