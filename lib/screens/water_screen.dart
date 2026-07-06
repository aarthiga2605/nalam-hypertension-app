import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../services/storage_service.dart'; 
import 'package:google_fonts/google_fonts.dart';

class WaterScreen extends StatefulWidget {
  const WaterScreen({super.key});

  @override
  State<WaterScreen> createState() => _WaterScreenState();
}

class _WaterScreenState extends State<WaterScreen> {
  
  @override
  void initState(){
    super.initState();
    loadWaterData();
    loadWeeklyWater();
  }

  Future<void> loadWaterData() async {
    await StorageService.checkDailyReset();
    List<bool> savedWater = await StorageService.loadWater();
    setState(() {
      water = savedWater;
      });
  }

  List<bool> water = List.generate(6, (_) => false);

  List<int> weeklyWater = List.generate(7, (_) => 0);

  Future<void> loadWeeklyWater() async {
    Map<String, int> history = await StorageService.getWaterHistory(7);
    List<int> temp = List.generate(7, (_) => 0);
    for (int i = 0; i < 7; i++) {
      DateTime date =
        DateTime.now().subtract(Duration(days: i));
        String key =
        date.toIso8601String().split('T')[0];
        int weekdayIndex =
        date.weekday - 1;
        temp[weekdayIndex] =
        history[key] ?? 0;
    }
    
    setState(() {
      weeklyWater = temp;
    });
  }

  final List<String> weekDays = [
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Sat",
    "Sun",
  ];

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
    final now = DateTime.now();
    final currentDayIndex = now.weekday - 1;

    int todayWater = water.where((e) => e).length;

    List<int> updatedWeeklyWater = List.from(weeklyWater);
    updatedWeeklyWater[currentDayIndex] = todayWater;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF5),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              children: [
                const SizedBox(height: 10),

                Text(
                  "💧 Water Tracker",
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: primaryBlue,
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
                  value: todayWater / 6,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(20),
                  backgroundColor: Colors.grey.shade300,
                  color: primaryBlue,
                ),

                const SizedBox(height: 10),

                Text(
                  "$todayWater / 6 tumblers today",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 30),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: primaryBlue.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Column(
                    children: [
                      const Text(
                        "Today's Water",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceEvenly,
                        children: List.generate(
                          6,
                          (index) => GestureDetector(
                            onTap: () async {
                              setState(() {
                                water[index] = !water[index];
                              });

                              await StorageService.saveWater(water);

                              await StorageService.saveWaterForToday(
                                water.where((e) => e).length,
                              );

                              await loadWeeklyWater();
                              
                            },

                            child: Text(
                              water[index] ? "🥤" : "🔵",
                              style: const TextStyle(
                                fontSize: 34,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "📅 Weekly Overview",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      ...List.generate(
                        weekDays.length,
                        (index) => Padding(
                          padding:
                              const EdgeInsets.symmetric(
                            vertical: 6,
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 45,
                                child: Text(
                                  weekDays[index],
                                  style: const TextStyle(
                                    fontWeight:
                                        FontWeight.w600,
                                  ),
                                ),
                              ),

                              Expanded(
                                child: Text(
                                  List.generate(
                                    updatedWeeklyWater[index],
                                    (i) => "🥤",
                                  ).join() +
                                      List.generate(
                                        6 -
                                            updatedWeeklyWater[
                                                index],
                                        (i) => "⚪",
                                      ).join(),
                                  style: const TextStyle(
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}