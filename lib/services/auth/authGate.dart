import 'package:chat_app/services/auth/auth_screen.dart';
import 'package:chat_app/screens/recentChat/recentChat_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Authgate extends StatelessWidget {
  const Authgate({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return RecentchatScreen();
          } else {
            return const AuthScreen();
          }
        },
      ),
    );
  }
}
