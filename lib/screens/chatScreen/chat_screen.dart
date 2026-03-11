import 'package:chat_app/services/auth/auth_service.dart';
import 'package:chat_app/services/firebase_service.dart';
import 'package:chat_app/services/hive/local_db.dart';
import 'package:chat_app/widgets/chat_bubble.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Chatview extends StatefulWidget {
  final String receiverID;
  final String receiverEmail;
  final String name;
  const Chatview({
    super.key,
    required this.name,
    required this.receiverID,
    required this.receiverEmail,
  });

  @override
  State<Chatview> createState() => _ChatviewState();
}

class _ChatviewState extends State<Chatview> {
  TextEditingController _messageController = TextEditingController();

  //DB
  final localDB = LocalDb();
  List localMessages = [];
  String chatRoomId = "";

  //Services
  final authService = AuthService();

  final chatService = Chatservice();

  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final senderId = authService.getcurrentUser()!.uid;

    List ids = [senderId, widget.receiverID];
    ids.sort();

    chatRoomId = ids.join("_");

    localMessages = localDB.getMessages(chatRoomId);
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        Future.delayed(Duration(milliseconds: 100), () {
          scrolldown();
        });
      } else {
        print("Text field unfocused");
      }
    });
  }

  void scrolldown() {
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: Duration(milliseconds: 300),
      curve: Curves.fastOutSlowIn,
    );
  }

  void sendMessage() {
    String message = _messageController.text.trim();
    if (message.isNotEmpty) {
      chatService.sendMessage(widget.receiverID, message);
      _messageController.clear();
      Future.delayed(Duration(milliseconds: 100), () {
        scrolldown();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(title: Text(widget.name)),
      body: Column(
        children: [
          Expanded(child: _buildMessagesList()),
          _buildUserInput(),
        ],
      ),
    );
  }

  Widget _buildMessagesList() {
    final senderId = authService.getcurrentUser()!.uid;

    return StreamBuilder(
      stream: chatService.getMessages(widget.receiverID, senderId),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          for (var doc in snapshot.data!.docs) {
            Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

            data['messageId'] = doc.id;

            if (data['timestamp'] != null) {
              data['timestamp'] = (data['timestamp'] as Timestamp).toDate();
            }

            // Check if message already exists in Hive
            bool exists = localMessages.any(
              (m) => m['messageId'] == data['messageId'],
            );

            if (!exists) {
              print("New message from Firebase: $data"); // 👈 only new message
              localDB.saveMessage(chatRoomId, data);
            }
          }

          localMessages = localDB.getMessages(chatRoomId);
          Future.delayed(Duration(milliseconds: 100), () {
            scrolldown();
          });
        }

        return ListView.builder(
          controller: _scrollController,
          reverse: false,
          itemCount: localMessages.length,
          itemBuilder: (context, index) {
            final data = localMessages[index];

            bool currentUser =
                data['senderId'] == authService.getcurrentUser()!.uid;

            return Container(
              alignment: currentUser
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: ChatBubble(
                message: data['text'],
                isSentByCurrentUser: currentUser,
              ),
            );
          },
        );
      },
    );
  }

  // Widget _buildMessageItem(DocumentSnapshot doc) {
  //   Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
  //   //why data not have exact message fix it
  //   print("Firestore message data: $data");
  //   bool currentUser = data['senderId'] == authService.getcurrentUser()!.uid;
  //   var alignment = currentUser ? Alignment.centerRight : Alignment.centerLeft;

  //   return Container(
  //     alignment: alignment,
  //     child: Column(
  //       crossAxisAlignment: currentUser
  //           ? CrossAxisAlignment.end
  //           : CrossAxisAlignment.start,
  //       children: [
  //         ChatBubble(
  //           message: data['text'] ?? 'not send message',
  //           isSentByCurrentUser: currentUser,
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildUserInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            blurRadius: 5,
            color: Colors.black12,
            offset: Offset(0, -1),
          ),
        ],
      ),
      child: Row(
        children: [
          /// Text Field
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                focusNode: _focusNode,
                controller: _messageController,
                decoration: const InputDecoration(
                  hintText: "Type a message...",
                  border: InputBorder.none,
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          /// Send Button
          Container(
            decoration: const BoxDecoration(
              color: Colors.blue,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: sendMessage,
            ),
          ),
        ],
      ),
    );
  }
}
