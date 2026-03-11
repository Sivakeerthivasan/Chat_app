import 'package:chat_app/services/auth/authGate.dart';
import 'package:chat_app/services/auth/auth_screen.dart';
import 'package:chat_app/screens/recentChat/recentChat_controller.dart';
import 'package:chat_app/themes/light_mode.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  await Hive.initFlutter();
  await Hive.openBox('chatMessages');
  runApp(
    ChangeNotifierProvider(
      create: (context) => RecentchatController(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: lightmode,
      home: Authgate(),
    );
  }
}
