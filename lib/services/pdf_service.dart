import 'package:pdf/widgets.dart' as pw;
import 'pdf_storage_service.dart';
import 'storage_service.dart';

class PdfService {
  static Future<void> generateMedicineReport({
    required bool concor,
    required bool rosuvas,
    required bool livogen,
    required List<String> medicineTimes,
  }) async {
    final pdf = pw.Document();

    String today = DateTime.now().toString().split(' ')[0];

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [

            pw.Text(
              "NALAM MEDICINE REPORT",
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(height: 10),

            pw.Text(
              "Generated on: $today",
              style: const pw.TextStyle(fontSize: 14),
            ),

            pw.SizedBox(height: 20),

            pw.Table.fromTextArray(
              border: pw.TableBorder.all(),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
              ),
              headers: const [
                "Medicine",
                "Scheduled Time",
                "Time Taken",
                "Status",
              ],
              data: [
                [
                  "Concor 5 mg",
                  "9:00 AM",
                  medicineTimes[0].isEmpty
                      ? "-"
                      : medicineTimes[0],
                  concor ? "Taken" : "Not Taken",
                ],
                [
                  "Rosuvas 10",
                  "7:45 AM",
                  medicineTimes[1].isEmpty
                      ? "-"
                      : medicineTimes[1],
                  rosuvas ? "Taken" : "Not Taken",
                ],
                [
                  "Livogen-XT",
                  "1:00 PM",
                  medicineTimes[2].isEmpty
                      ? "-"
                      : medicineTimes[2],
                  livogen ? "Taken" : "Not Taken",
                ],
              ],
            ),
          ],
        ),
      ),
    );

    await PdfStorageService.savePdf(
      pdf,
      "Medicine_Report",
    );
  }

  static Future<void> generateMedicineHistoryReport({
    required Map<String, List<List<bool>>> history,
    }) async {
      final pdf = pw.Document();
      List<List<String>> rows = [];
      for (final entry in history.entries) {
        final date = entry.key;
        final medicines = entry.value;
        final times =
        await StorageService.getMedicineTimesForDate(date);
        
        rows.add([
          date,
          "Concor 5 mg",
          "9:00 AM",
          times[0].isEmpty ? "-" : times[0],
          medicines[0][0] ? "Taken" : "Not Taken",
        ]);
        
        rows.add([
          date,
          "Rosuvas 10",
          "7:45 AM",
          times[1].isEmpty ? "-" : times[1],
          medicines[1][0] ? "Taken" : "Not Taken",
        ]);
        
        rows.add([
          date,
          "Livogen-XT",
          "1:00 PM",
          times[2].isEmpty ? "-" : times[2],
          medicines[2][1] ? "Taken" : "Not Taken",
        ]);
      }
      
      pdf.addPage(
        pw.Page(
          build: (context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "NALAM MEDICINE HISTORY",
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              
              pw.SizedBox(height: 20),
              
              pw.Table.fromTextArray(
                border: pw.TableBorder.all(),
                headers: const [
                  "Date",
                  "Medicine",
                  "Scheduled Time",
                  "Time Taken",
                  "Status",
                ],
                data: rows,
              ),
            ],
          ),
        ),
      );

      await PdfStorageService.savePdf(
        pdf,
        "Medicine_History_Report",
      );
    }
}