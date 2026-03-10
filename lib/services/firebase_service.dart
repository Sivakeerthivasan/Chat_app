import 'package:chat_app/models/chatMessage_model.dart';
import 'package:chat_app/models/user_model.dart';
import 'package:chat_app/services/auth/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Chatservice {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  Stream<List<UserModel>> fetchUsers() {
    print("Listening to users collection");

    return _firestore.collection('users').snapshots().map((snapshot) {
      print("Total users in firestore: ${snapshot.docs.length}");

      return snapshot.docs.map((doc) {
        return UserModel.fromFirestore(doc.id, doc.data());
      }).toList();
    });
  }

  //Send a message
  Future<void> sendMessage(String receiverId, String message) async {
    final currentUserId = _authService.currentUser?.uid;
    final currentUserEmail = _authService.currentUser?.email!.split('@')[0];
    final Timestamp timestamp = Timestamp.now();

    //Create a new message
    ChatMessage chatMessage = ChatMessage(
      senderId: currentUserId!,
      senderEmail: currentUserEmail!,
      receiverID: receiverId,
      message: message,
      timestamp: timestamp,
    );

    //construct chatroom id for two users
    List<String> ids = [currentUserId, receiverId];
    ids.sort();
    String chatRoomId = ids.join('_');

    //Save the message to Firestore DB
    await _firestore
        .collection('chatrooms')
        .doc(chatRoomId)
        .collection('messages')
        .add(chatMessage.toMap());
    print("Message sent to Firestore: ${chatMessage.toMap()}");
  }

  //Get a message
  Stream<QuerySnapshot> getMessages(String receiverId, String otherUserId) {
    final currentUserId = _authService.currentUser?.uid;

    //construct chatroom id for two users
    List<String> ids = [currentUserId!, receiverId];
    ids.sort();
    String chatRoomId = ids.join('_');

    return _firestore
        .collection('chatrooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }
}
