import 'package:hive/hive.dart';

class LocalDb {
  final Box messageBox = Hive.box('chatMessages');

  //save the message locally
  void saveMessage(String chatRoomId, Map<String, dynamic> message) {
    List messages = messageBox.get(chatRoomId, defaultValue: []);

    bool exists = messages.any((m) => m['messageId'] == message['messageId']);

    if (!exists) {
      messages.add(message);
      print("Saved to Hive: $message"); // 👈 debug
    }

    messageBox.put(chatRoomId, messages);
  }

  // Get messages locally
  List getMessages(String chatRoomId) {
    return messageBox.get(chatRoomId, defaultValue: []);
  }
}
