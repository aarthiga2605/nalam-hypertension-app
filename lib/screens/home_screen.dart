import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/quotes.dart';
import '../services/storage_service.dart';
import 'navigation_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int waterCount = 0;
  int medicineCount = 0;
  int wellnessCount = 0;
  int dietCount = 0;

  @override
  void initState() {
    super.initState();
    loadHomeData();
  }

  Future<void> loadHomeData() async {
    await StorageService.checkDailyReset();
    List<bool> water = await StorageService.loadWater();
    List<List<bool>> medicine = await StorageService.loadMedicine();
    Map<String, List<bool>> wellness = await StorageService.loadWellness();
    Map<String, int> diet = await StorageService.loadDiet();
    int waterCompleted =
      water.where((e) => e).length;
    int medicineCompleted = medicine
      .expand((row) => row)
      .where((e) => e)
      .length;
    int yogaCompleted =
      wellness["yoga"]!
          .where((e) => e)
          .length;
    int walkCompleted =
      wellness["walk"]!
          .where((e) => e)
          .length;
    setState(() {
      waterCount = waterCompleted;
      medicineCount = medicineCompleted;
      wellnessCount = yogaCompleted + walkCompleted;
      dietCount =
        diet["almonds"]! +
        diet["cashews"]!;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 30),

              Center(
                child: Text(
                   "🌸 Nalam",
                   style: GoogleFonts.poppins(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: primaryBlue,
                    letterSpacing: 1,
                    ),
                ),
              ),

              const SizedBox(height: 20),

              Center(
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    getGreeting(),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: primaryBlue,
                      ),
                  ),
                ),
              ), 

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: accentPink,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  getDailyQuote(),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              _infoCard(
                icon: Icons.medication,
                title: "Medicine",
                subtitle: "$medicineCount / 3 medicines taken",
                cardColor: accentTeal,
                onTap: (){
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NavigationScreen(initialIndex: 1),
                    )
                  );
                }
              ),

              const SizedBox(height: 15),

              _infoCard(
                icon: Icons.water_drop,
                title: "Water",
                subtitle: "$waterCount / 6 tumblers today",
                cardColor: primaryBlue,
                onTap: (){
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NavigationScreen(initialIndex: 2),
                    )
                  );
                }
              ),

              const SizedBox(height: 15),

              _infoCard(
                icon: Icons.restaurant,
                title: "DASH Diet",
                subtitle: "$dietCount / 8 nuts completed",
                cardColor: accentYellow,
                onTap: (){
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NavigationScreen(initialIndex: 4),
                    )
                  );
                }
              ),

              const SizedBox(height: 15),

              _infoCard(
                icon: Icons.self_improvement,
                title: "Wellness",
                subtitle: "$wellnessCount / 14 activities completed",
                cardColor: accentRed,
                onTap: (){
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NavigationScreen(initialIndex: 3),
                    )
                  );
                }
              ),

              ElevatedButton(
                onPressed: () async {
                  await NotificationService.checkPendingNotifications();
                },
                child: const Text("Test Schedule"),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color cardColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      
      child: Row(
        children: [
          Icon(
            icon,
            size: 30,
            color: Colors.white,
          ),
          
          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.white,
                  ),
                ),

                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.arrow_forward_ios,
            color: Colors.white,
            size: 18,
          ),
        ],
      ),
    ),
  );
  }
}