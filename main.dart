import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const OmanParkingApp());
}

class OmanParkingApp extends StatelessWidget {
  const OmanParkingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'OmanParking',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2CB67D),
          primary: const Color(0xFF102A43),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7FA),
      ),
      home: const LoginPage(),
    );
  }
}