import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart';

/// Saves [rows] (first row = headers) as an .xlsx file through the system save
/// dialog. Numbers stay numbers so Excel can sum them; everything else is text.
/// Returns true when the file was saved.
Future<bool> saveXlsx({
  required String dialogTitle,
  required String fileName,
  required String sheetName,
  required List<List<Object?>> rows,
}) async {
  final workbook = Workbook();
  try {
    final sheet = workbook.worksheets[0];
    sheet.name = sheetName.length > 31 ? sheetName.substring(0, 31) : sheetName;
    for (var r = 0; r < rows.length; r++) {
      for (var c = 0; c < rows[r].length; c++) {
        final v = rows[r][c];
        final cell = sheet.getRangeByIndex(r + 1, c + 1);
        if (v is num) {
          cell.setNumber(v.toDouble());
        } else {
          cell.setText(v?.toString() ?? '');
        }
        if (r == 0) cell.cellStyle.bold = true;
      }
    }
    final cols = rows.isEmpty ? 0 : rows.first.length;
    for (var c = 1; c <= cols; c++) {
      sheet.autoFitColumn(c);
    }
    final bytes = Uint8List.fromList(workbook.saveAsStream());
    final saved = await FilePicker.platform.saveFile(
      dialogTitle: dialogTitle,
      fileName: fileName.endsWith('.xlsx') ? fileName : '$fileName.xlsx',
      bytes: bytes,
      type: FileType.custom,
      allowedExtensions: const ['xlsx'],
    );
    return saved != null;
  } finally {
    workbook.dispose();
  }
}
