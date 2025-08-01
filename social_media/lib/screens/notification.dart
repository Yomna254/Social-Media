import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final DatabaseReference notificationsRef = FirebaseDatabase.instance
      .ref()
      .child("notifications");
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: Text("Notifications",style: TextStyle(color: Color.fromARGB(213, 16, 43, 24),fontWeight: FontWeight.bold),)),
      body: Expanded(
        child: StreamBuilder(
          stream: notificationsRef.onValue,
          builder: (context, snapshot) {
            if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
              final Map<String, dynamic> data = Map<String, dynamic>.from(
                snapshot.data!.snapshot.value as Map,
              );
              final notifications =
                  data.values.map((e) => Map<String, dynamic>.from(e)).toList();
              return ListView.builder(
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ListTile(
                      tileColor: Color.fromARGB(255, 237, 245, 240),
                      title: Text(notifications[index]['title'] ?? '',style: TextStyle(fontSize: 20),),
                      subtitle: Text(notifications[index]['body'] ?? ''),
                    ),
                  );
                },
              );
            } else {
              return Center(child: Text("No notifications yet"));
            }
          },
        ),
      ),
    );
  }
}
