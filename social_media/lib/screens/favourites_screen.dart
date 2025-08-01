import 'package:flutter/material.dart';
import 'package:social_media/favPosts_model.dart';
import 'package:social_media/screens/database_helper.dart';
import 'package:firebase_database/firebase_database.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  List<Map<String, dynamic>> favPosts = [];
  @override
  void initState() {
    super.initState();
    loadFavPosts();
  }

  Future<void> loadFavPosts() async {
    List<FavPost> savedFavs = await getPosts();

    for (var fav in savedFavs) {
      // Fetch post data by ID from Firebase Realtime DB
      final ref = FirebaseDatabase.instance.ref('posts/${fav.postId}');
      final snapshot = await ref.get();

      if (snapshot.exists) {
        Map<String, dynamic> post = Map<String, dynamic>.from(
          snapshot.value as Map,
        );
        favPosts.add(post);
      }
    }

    setState(() {});
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp is int) {
      final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      return "${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute}";
    }
    return "Unknown time";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Favourites")),
      body:
          favPosts.isEmpty
              ? Center(child: Text("No liked posts yet."))
              : ListView.builder(
                itemCount: favPosts.length,
                itemBuilder: (context, index) {
                  final post = favPosts[index];
                  return Card(
                    margin: EdgeInsets.all(10),
                    child: Padding(
                      padding: EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post["username"],
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _formatTimestamp(post["time"]),
                            style: TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                          SizedBox(height: 5),
                          Text(
                            post["post title"],
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(post["post body"]),
                        ],
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
