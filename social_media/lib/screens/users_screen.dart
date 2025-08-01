import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:social_media/screens/chat_screen.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  DatabaseReference usersRef = FirebaseDatabase.instance.ref().child("users");
  String? currentUsername;
  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  void _loadUsername() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? username = preferences.getString("name");
    if (username != null) {
      setState(() {
        currentUsername = username;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          "Users",
          style: TextStyle(
            color: Color.fromARGB(213, 16, 43, 24),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body:
          currentUsername == null
              ? Center(child: CircularProgressIndicator())
              : StreamBuilder(
                stream: usersRef.onValue,
                builder: (context, snapshot) {
                  if (!snapshot.hasData ||
                      snapshot.data!.snapshot.value == null) {
                    return Center(child: Text("No users yet"));
                  }
                  List<Map<String, dynamic>> allUsers = [];
                  List<Map<String, dynamic>> users = [];
                  if (snapshot.data!.snapshot.value != null) {
                    final data = Map<String, dynamic>.from(
                      snapshot.data!.snapshot.value as Map,
                    );
                    allUsers =
                        data.values
                            .map((e) => Map<String, dynamic>.from(e))
                            .toList();
                    users =
                        allUsers
                            .where((user) => user['name'] != currentUsername)
                            .toList();
                    if (users.isEmpty) {
                      return Center(child: Text("no users yet"));
                    }
                  }
                  return ListView.builder(
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      return Card(
                        color: Color.fromARGB(255, 237, 245, 240),
                        child: ListTile(
                          title: Text(
                            users[index]['name'],
                            style: TextStyle(
                              color: Color.fromARGB(213, 16, 43, 24),
                            ),
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => ChatScreen(
                                      senderName: currentUsername!,
                                      recieverName: users[index]['name'],
                                    ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
    );
  }
}
