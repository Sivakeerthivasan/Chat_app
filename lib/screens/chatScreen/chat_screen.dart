import 'package:chat_app/services/auth/auth_service.dart';
import 'package:chat_app/services/firebase_service.dart';
import 'package:chat_app/widgets/chat_bubble.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Chatview extends StatefulWidget {
  final String receiverID;
  final String receiverEmail;
  final String name;
  Chatview({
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

  //Services
  final authService = AuthService();

  final chatService = Chatservice();

  FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        print("Text field focused");
        Future.delayed(Duration(milliseconds: 500), () {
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
    // Scroll to the bottom of the messages list
    // You can implement this using a ScrollController
  }

  void sendMessage() {
    String message = _messageController.text.trim();
    if (message.isNotEmpty) {
      chatService.sendMessage(widget.receiverID, message);
      _messageController.clear();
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
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final messages = snapshot.data!.docs;
        return ListView(
          controller: _scrollController,
          reverse: true,
          children: [
            ...snapshot.data!.docs.map((doc) => _buildMessageItem(doc)),
          ],
        );
      },
    );
  }

  Widget _buildMessageItem(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    //why data not have exact message fix it
    print("Firestore message data: $data");
    bool currentUser = data['senderId'] == authService.getcurrentUser()!.uid;
    var alignment = currentUser ? Alignment.centerRight : Alignment.centerLeft;

    return Container(
      alignment: alignment,
      child: Column(
        crossAxisAlignment: currentUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          ChatBubble(
            message: data['text'] ?? 'not send message',
            isSentByCurrentUser: currentUser,
          ),
        ],
      ),
    );
  }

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
