import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'package:google_fonts/google_fonts.dart'; 
import 'services/notification_service.dart';
import 'screens/splash_screen.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await NotificationService.initialize();

  runApp(const NalamApp());

  final androidImplementation =
    NotificationService.notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
  
  final canSchedule =
    await androidImplementation?.canScheduleExactNotifications();
    
  print("Can schedule exact notifications: $canSchedule");
}

class NalamApp extends StatelessWidget {
  const NalamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Nalam",
      theme: ThemeData(
        scaffoldBackgroundColor: creamBackground,
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: const SplashScreen(),
    );
  }
}