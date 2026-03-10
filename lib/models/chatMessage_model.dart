import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String senderEmail;
  final String senderId;
  final String message;
  final String receiverID;
  final Timestamp timestamp;

  ChatMessage({
    required this.senderEmail,
    required this.senderId,
    required this.message,
    required this.receiverID,
    required this.timestamp,
  });

  //convert to map
  Map<String, dynamic> toMap() {
    return {
      'senderEmail': senderEmail,
      'senderId': senderId,
      'text': message,
      'receiverID': receiverID,
      'timestamp': timestamp,
    };
  }
}
