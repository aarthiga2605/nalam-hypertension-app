import 'dart:math';
import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../services/storage_service.dart';
import 'package:google_fonts/google_fonts.dart';

class DietScreen extends StatefulWidget {
  const DietScreen({super.key});

  @override
  State<DietScreen> createState() => _DietScreenState();
}

class _DietScreenState extends State<DietScreen> {
  int almonds = 0;
  int cashews = 0;

  @override
  void initState() {
    super.initState();
    loadDietData();
  }
  
  Future<void> loadDietData() async {
    await StorageService.checkDailyReset();
    final data = await StorageService.loadDiet();
    setState(() {
      almonds = data["almonds"]!;
      cashews = data["cashews"]!;
    });
  }

  Future<void> saveDietData() async {
    await StorageService.saveDiet(
      almonds,
      cashews,
    );
  }

  final List<String> dashFoods = [
    "🥣 Idli",
    "🥞 Dosa",
    "🫓 Chapati",
    "🍎 Apple",
    "🍌 Banana",
    "🥭 Mango",
    "🥒 Cucumber",
    "🍈 Guava",
    "🥬 Poriyal",
    "🥣 Dal",
    "🍲 Sambar",
    "🍵 Rasam",
    "🥛 Curd",
    "🌱 Sprouts",
    "🌾 Millet",
  ];

  final List<String> healthQuotes = [
    "Healthy habits are built one meal at a time.",
    "Nourish your body today and thank yourself tomorrow.",
    "Small healthy choices add up.",
    "Food is medicine when chosen wisely.",
    "Every healthy meal is an act of self-care.",
  ];

  List<String> getTodaySuggestions() {
    final random = Random(DateTime.now().day);

    List<String> foods = List.from(dashFoods);
    foods.shuffle(random);

    return foods.take(5).toList();
  }

  String getTodayQuote() {
    return healthQuotes[
        DateTime.now().day % healthQuotes.length];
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
    double progress = (almonds + cashews) / 8;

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
                  "🥗 DASH Diet",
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
                  "${almonds + cashews} / 8 nuts completed",
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 30),

                _nutTracker(
                  title: "🌰 Almond Tracker",
                  emoji: "🌰",
                  count: almonds,
                  onTap: (index) async {
                    setState(() {
                      almonds =
                          almonds == index + 1 ? index : index + 1;
                    });

                    await saveDietData();
                  },
                ),

                const SizedBox(height: 20),

                _nutTracker(
                  title: "🥜 Cashew Tracker",
                  emoji: "🥜",
                  count: cashews,
                  onTap: (index) async {
                    setState(() {
                      cashews =
                          cashews == index + 1 ? index : index + 1;
                    });

                    await saveDietData();
                  },
                ),

                const SizedBox(height: 25),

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
                        "📋 Today's DASH Suggestions",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      ...getTodaySuggestions().map(
                        (food) => Padding(
                          padding:
                              const EdgeInsets.symmetric(
                                  vertical: 6),
                          child: Text(
                            "• $food",
                            style: const TextStyle(
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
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
                        "💚 Daily Motivation",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        getTodayQuote(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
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

  Widget _nutTracker({
    required String title,
    required String emoji,
    required int count,
    required Function(int) onTap,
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
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceEvenly,
            children: List.generate(
              4,
              (index) => GestureDetector(
                onTap: () => onTap(index),
                child: Text(
                  index < count ? emoji : "⚪",
                  style: const TextStyle(
                    fontSize: 32,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}