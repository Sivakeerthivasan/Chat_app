import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final Timestamp? lastMessageTime; // New field for last message time

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.lastMessageTime,
  });

  factory UserModel.fromFirestore(String id, Map<String, dynamic> data) {
    return UserModel(
      id: id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      lastMessageTime: data['lastMessageTime'], // Fetch last message time
    );
  }
}
