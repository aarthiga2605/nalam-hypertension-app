import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../services/storage_service.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/pdf_service.dart';

class MedicineScreen extends StatefulWidget {
  const MedicineScreen({super.key});

  @override
  State<MedicineScreen> createState() => _MedicineScreenState();
}

class _MedicineScreenState extends State<MedicineScreen> {
  bool concor = false;
  bool rosuvas = false;
  bool livogen = false;
  List<String> medicineTimes =
    List.generate(3, (_) => "");

  @override
  void initState() {
    super.initState();
    loadMedicineData();
  }
  
  Future<void> loadMedicineData() async {
      List<List<bool>> savedData = await StorageService.loadMedicine();
      medicineTimes = await StorageService.loadMedicineTimes();
      setState(() {
         concor = savedData[0][0];
         rosuvas = savedData[1][0];
         livogen = savedData[2][1];
      });
  }

  String currentTime() {
    final now = DateTime.now();
    int hour = now.hour % 12;
    if (hour == 0) hour = 12;
    String minute =
      now.minute.toString().padLeft(2, '0');
    String period =
      now.hour >= 12 ? "PM" : "AM";
    return "$hour:$minute $period";
  }

  Future<void> saveMedicineData() async {
    List<List<bool>> data = [
      [concor, false, false],
      [rosuvas, false, false],
      [false, livogen, false],
    ];

    await StorageService.saveMedicine(data);

    await StorageService.saveMedicineForToday(data);

    await StorageService.saveMedicineTimes(
      medicineTimes,
    );
  }

  String getCurrentDate() {
    final now = DateTime.now();

    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];

    return "${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}";
  }

  @override
  Widget build(BuildContext context) {
    int completed = [
      concor,
      rosuvas,
      livogen,
    ].where((e) => e).length;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF5),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              children: [
                const SizedBox(height: 10),

                Center(
                  child: Text(
                    "💊 Medicine Tracker",
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: primaryBlue,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  getCurrentDate(),
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 20),

                LinearProgressIndicator(
                  value: completed / 3,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(20),
                  backgroundColor: Colors.grey.shade300,
                  color: accentTeal,
                ),

                const SizedBox(height: 10),

                Text(
                  "$completed / 3 medicines taken (${(completed / 3 * 100).toInt()}%)",
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 25),

                Table(
                  border: TableBorder.all(
                    color: Colors.grey.shade300,
                  ),

                  columnWidths: const {
                    0: FlexColumnWidth(3),
                    1: FlexColumnWidth(),
                    2: FlexColumnWidth(),
                    3: FlexColumnWidth(),
                  },

                  children: [
                    const TableRow(
                      children: [
                        SizedBox(
                          height: 50,
                          child: Center(
                            child: Text(
                              "Medicine",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(
                          height: 50,
                          child: Center(
                            child: Text(
                              "AM",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(
                          height: 50,
                          child: Center(
                            child: Text(
                              "Noon",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(
                          height: 50,
                          child: Center(
                            child: Text(
                              "PM",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    medicineRow(
                      "Concor 5 mg",
                      concor,
                      () async {
                        setState(() {
                          concor = !concor;
                          medicineTimes[0] = concor ? currentTime() : "";
                        });
                        saveMedicineData();
                      },
                      true,
                      false,
                      false,
                    ),

                    medicineRow(
                      "Rosuvas 10",
                      rosuvas,
                      () async {
                        setState(() {
                          rosuvas = !rosuvas;
                          medicineTimes[1] = rosuvas ? currentTime() : "";
                        });

                        saveMedicineData();
                      },
                      true,
                      false,
                      false,
                    ),

                    medicineRow(
                      "Livogen-XT",
                      livogen,
                      () async {
                        setState(() {
                          livogen = !livogen;
                          medicineTimes[2] = livogen ? currentTime() : "";
                        });
                        saveMedicineData();
                      },
                      false,
                      true,
                      false,
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                ElevatedButton.icon(
                  onPressed: () async {
                   await showReportRangeDialog();
                  },
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text("Export Report"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  TableRow medicineRow(
    String medicine,
    bool taken,
    VoidCallback onTap,
    bool morning,
    bool afternoon,
    bool night,
  ) {
    Widget buildCell(bool active) {
      if (!active) {
        return Center(
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.grey.shade400,
                width: 2,
              ),
            ),
          ),
        );
      }

      return GestureDetector(
        onTap: onTap,
        child: Center(
          child: Text(
            taken ? "✅" : "⭕",
            style: const TextStyle(
              fontSize: 26,
            ),
          ),
        ),
      );
    }

    return TableRow(
      children: [
        SizedBox(
          height: 60,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                medicine,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),

        SizedBox(
          height: 60,
          child: buildCell(morning),
        ),

        SizedBox(
          height: 60,
          child: buildCell(afternoon),
        ),

        SizedBox(
          height: 60,
          child: buildCell(night),
        ),
      ],
    );
  }

  Future<void> showReportRangeDialog() async {
  final Map<String, int> ranges = {
    "Today": 1,
    "Past 2 Weeks": 14,
    "Past Month": 30,
    "Past 6 Months": 180,
    "Past Year": 365,
  };
  
  await showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Select Report Range"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ranges.entries.map((entry) {
            return ListTile(
              title: Text(entry.key),
              onTap: () async {
                Navigator.pop(context);

                final history =
                    await StorageService.getMedicineHistory(entry.value);

                await PdfService.generateMedicineHistoryReport(
                  history: history,
                );
              },
            );
          }).toList(),
        ),
      );
    },
  );
}
}