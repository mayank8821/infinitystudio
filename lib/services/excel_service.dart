import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:infinity_studio_client/models/data_model.dart';

class ExcelService {
  static Future<void> generateAndShareExcel(List<Client> clients, String dateStr) async {
    var excel = Excel.createExcel();
    Sheet sheetObject = excel['Sheet1'];

    // Add Headers
    List<String> headers = [
      "No.",
      "Name",
      "Mobile",
      "Service Type",
      "Paid (₹)",
      "Due (₹)",
      "Status",
      "Comments",
      "Date"
    ];

    sheetObject.appendRow(headers.map((e) => TextCellValue(e)).toList());

    // Add Data Rows
    for (int i = 0; i < clients.length; i++) {
        final client = clients[i];
        sheetObject.appendRow([
            IntCellValue(i + 1),
            TextCellValue(client.name),
            TextCellValue(client.mobile),
            TextCellValue(client.serviceType),
            DoubleCellValue(client.amountPaid),
            DoubleCellValue(client.amountRemaining),
            TextCellValue(client.status),
            TextCellValue(client.comments),
            TextCellValue(client.date.toIso8601String().split('T')[0]),
        ]);
    }

    // Save to file
    var fileBytes = excel.save();
    if (fileBytes != null) {
      final directory = await getTemporaryDirectory();
      final String filePath = "${directory.path}/clients_$dateStr.xlsx";
      File(filePath)
        ..createSync(recursive: true)
        ..writeAsBytesSync(fileBytes);

      // Share
      final result = await Share.shareXFiles([XFile(filePath)], text: 'Client List - $dateStr');
    }
  }
}
