import 'package:flutter/material.dart';
import '../constants/colors.dart';

import 'home_screen.dart';
import 'medicine_screen.dart';
import 'water_screen.dart';
import 'wellness_screen.dart';
import 'diet_screen.dart';

class NavigationScreen extends StatefulWidget {
  final int initialIndex;

  const NavigationScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<NavigationScreen> createState() =>
      _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  late int currentIndex;

  final screens = const [
    HomeScreen(),
    MedicineScreen(),
    WaterScreen(),
    WellnessScreen(),
    DietScreen(),
  ];
  
  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[currentIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        
        selectedItemColor: primaryBlue,
        unselectedItemColor: Colors.grey,

        backgroundColor: Colors.white,
        
        elevation: 10,

        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },

        type: BottomNavigationBarType.fixed,

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.medication),
            label: "Medicine",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.water_drop),
            label: "Water",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.self_improvement),
            label: "Wellness",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant),
            label: "Diet",
          ),
        ],
      ),
    );
  }
}