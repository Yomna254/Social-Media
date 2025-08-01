import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class ChatScreen extends StatefulWidget {
  final String senderName;
  final String recieverName;
  const ChatScreen({
    super.key,
    required this.recieverName,
    required this.senderName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  TextEditingController messageCon = TextEditingController();
  DatabaseReference chatRef = FirebaseDatabase.instance.ref().child("chats");
  void sendMessage() {
    chatRef.push().set({
      "sender": widget.senderName,
      "reciever": widget.recieverName,
      "message": messageCon.text,
    });
    messageCon.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.recieverName,
          style: TextStyle(
            color: Color.fromARGB(213, 16, 43, 24),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream: chatRef.onValue,
              builder: (context, snapshot) {
                if (!snapshot.hasData ||
                    snapshot.data!.snapshot.value == null) {
                  return Center(child: Text("No messages yet"));
                }
                List<Map<String, dynamic>> allMessages = [];
                List<Map<String, dynamic>> Messages = [];
                if (snapshot.data!.snapshot.value != null) {
                  final data = Map<String, dynamic>.from(
                    snapshot.data!.snapshot.value as Map,
                  );
                  allMessages =
                      data.values
                          .map((e) => Map<String, dynamic>.from(e))
                          .toList();
                  Messages =
                      allMessages
                          .where(
                            (message) =>
                                (message["sender"] == widget.senderName ||
                                    message["sender"] == widget.recieverName) &&
                                (message["reciever"] == widget.recieverName ||
                                    message["reciever"] == widget.senderName),
                          )
                          .toList();
                  if (Messages.isEmpty) {
                    return Center(child: Text("No messages yet"));
                  }
                }
                return ListView.builder(
                  itemCount: Messages.length,
                  itemBuilder: (context, index) {
                    final sender = Messages[index]["sender"];
                    final message = Messages[index]["message"];
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Card(
                        color: Color.fromARGB(255, 237, 245, 240),
                        child: ListTile(
                          title: Text(sender),
                          subtitle: Text(message),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: messageCon,
                    decoration: InputDecoration(hintText: "Enter your message"),
                  ),
                ),
              ),
              IconButton(
                onPressed: sendMessage,
                icon: Icon(Icons.send, color: Color.fromARGB(213, 16, 43, 24)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
