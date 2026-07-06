import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../services/storage_service.dart';
import 'package:google_fonts/google_fonts.dart';

class WellnessScreen extends StatefulWidget {
  const WellnessScreen({super.key});

  @override
  State<WellnessScreen> createState() => _WellnessScreenState();
}

class _WellnessScreenState extends State<WellnessScreen> {
  List<bool> yogaDays = List.generate(7, (_) => false);
  List<bool> walkDays = List.generate(7, (_) => false);
  
  @override
  void initState() {
    super.initState();
    loadWellnessData();
  }

  Future<void> loadWellnessData() async {
    final data = await StorageService.loadWellness();
    setState(() {
      yogaDays = data["yoga"]!;
      walkDays = data["walk"]!;
    });
  }

  Future<void> saveWellnessData() async {
    await StorageService.saveWellness(
      yogaDays,
      walkDays,
    );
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
    int completedYoga =
        yogaDays.where((element) => element).length;

    int completedWalk =
        walkDays.where((element) => element).length;

    int completed = completedYoga + completedWalk;

    double progress = completed / 14;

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
                  "🧘 Wellness Tracker",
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
                  value: progress,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(20),
                  backgroundColor: Colors.grey.shade300,
                  color: accentTeal,
                ),

                const SizedBox(height: 10),

                Text(
                  "$completed / 14 activities completed",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 30),

                _activityCard(
                  title: "🧘 Yoga",
                  subtitle: "5:00 PM • 45 mins",
                  tracker: yogaDays,
                ),

                const SizedBox(height: 20),

                _activityCard(
                  title: "🚶 Walking",
                  subtitle: "Night • 20 mins",
                  tracker: walkDays,
                ),

                const SizedBox(height: 25),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: accentPink.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Column(
                    children: [
                      const Text(
                        "🌟 Weekly Wellness Score",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "${(progress * 100).toInt()}%",
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: primaryBlue,
                        ),
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        "Small steps every day create big changes.",
                        textAlign: TextAlign.center,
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

  Widget _activityCard({
    required String title,
    required String subtitle,
    required List<bool> tracker,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.black54,
            ),
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: List.generate(
              7,
              (index) => Column(
                children: [
                  Text(
                    weekDays[index],
                    style: const TextStyle(
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 5),

                  GestureDetector(
                    onTap: () async {
                      setState(() {
                        tracker[index] =
                            !tracker[index];
                      });

                      await saveWellnessData();
                    },
                    child: Text(
                      tracker[index]
                          ? "✅"
                          : "⭕",
                      style: const TextStyle(
                        fontSize: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}