import 'package:chat_app/models/user_model.dart';
import 'package:chat_app/screens/chatScreen/chat_screen.dart';
import 'package:chat_app/services/auth/auth_service.dart';
import 'package:chat_app/screens/recentChat/recentChat_controller.dart';
import 'package:chat_app/services/firebase_service.dart';
import 'package:chat_app/widgets/chat_card.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RecentchatScreen extends StatelessWidget {
  RecentchatScreen({super.key});

  final authService = AuthService();
  final chatService = Chatservice();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recent Chats'),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () {
              print('Refresh button pressed');
              authService.signOut();
            },
          ),
        ],
      ),
      body: _buildUserlist(),
    );
  }

  Widget _buildUserlist() {
    return StreamBuilder(
      stream: chatService.fetchUsers(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final users = snapshot.data as List<UserModel>;
        print('Users fetched: ${users.length}');
        return ListView(
          children: users
              .map((user) => _buildUserlistItem(user, context))
              .toList(),
        );
      },
    );
  }

  Widget _buildUserlistItem(UserModel user, BuildContext context) {
    return user.name != authService.getcurrentUser()?.email!.split('@')[0]
        ? ChatCard(
            name: user.name,
            onTap: () {
              print('Tapped on user: ${user.name}');
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Chatview(
                    name: user.name,
                    receiverID: user.id,
                    receiverEmail: user.email,
                  ),
                ),
              );
            },
          )
        : Container();
  }
}
