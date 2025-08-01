import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:social_media/favPosts_model.dart';
import 'package:social_media/screens/contact_us.dart';
import 'package:social_media/screens/favourites_screen.dart';
import 'package:social_media/screens/login.dart';
import 'package:social_media/screens/profile.dart';
import 'package:social_media/screens/users_screen.dart';
import 'database_helper.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:social_media/screens/notification.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  DatabaseReference ref = FirebaseDatabase.instance.ref().child("posts");

  @override
  void initstate() {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    void requestPermission() async {
      NotificationSettings settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print('User granted permission');
      } else {
        print('Permission denied');
      }
    }
  }

  Future<void> signOut(BuildContext context) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Are you sure you want to logout?"),
          content: Row(
            children: [
              TextButton(
                onPressed: () {
                  _auth.signOut();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => Login()),
                  );
                },
                child: Text(
                  "Logout",
                  style: TextStyle(
                    color: Color.fromARGB(213, 16, 43, 24),
                    fontSize: 18,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(
                  "Cancle",
                  style: TextStyle(
                    color: Color.fromARGB(213, 16, 43, 24),
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void AddPostDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: Text("Create Post"),
          children: [
            SimpleDialogOption(
              child: Text("➕ Add Post"),
              onPressed: () => CreatePost(context),
            ),
            SimpleDialogOption(
              child: Text("🖼 Add Image"),
              onPressed: () {
                // handle image
              },
            ),
            SimpleDialogOption(
              child: Text("🎥 Add Video"),
              onPressed: () {
                // handle video
              },
            ),
          ],
        );
      },
    );
  }

  void CreatePost(BuildContext context) async {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? username = prefs.getString('name');
    print("username : $username");
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("New Post"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(labelText: "Title"),
              ),
              TextField(
                controller: bodyController,
                decoration: InputDecoration(labelText: "Body"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                final postRef = ref.push();
                postRef.set({
                  "post id": postRef.key,
                  "post title": titleController.text,
                  "post body": bodyController.text,
                  "username": username ?? "unknown",
                  "time": ServerValue.timestamp,
                });
                Navigator.pop(context);
              },
              child: Text("Post"),
            ),
          ],
        );
      },
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp is int) {
      final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      return "${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute}";
    }
    return "Unknown time";
  }

  Set<String> likedPostIds = {};
  void onLikePressed(String postId, String username) async {
    bool alreadyLiked = await isPostLiked(postId, username);

    if (!alreadyLiked) {
      await insertPost(FavPost(postId: postId, username: username));
      setState(() {
        likedPostIds.add(postId);
      });
    } else {
      await deletePost(postId); // if you want to support unlike
      setState(() {
        likedPostIds.remove(postId);
      });
    }
  }

  void delete_post(String postId) async {
    DatabaseReference postRef = FirebaseDatabase.instance
        .ref()
        .child("posts")
        .child(postId);
    await postRef.remove();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Post deleted successfully")));
  }

  final newTitleCont = TextEditingController();
  final newBodyCont = TextEditingController();
  void update_post(String postId, String newTitle, String newBody) async {
    DatabaseReference postRef = FirebaseDatabase.instance
        .ref()
        .child("posts")
        .child(postId);

    await postRef.update({"post title": newTitle, "post body": newBody});

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Post updated successfully")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color.fromARGB(213, 16, 43, 24),
        onPressed: () {
          AddPostDialog(context);
        },
        child: Container(child: Icon(Icons.add, color: Colors.white, size: 40)),
      ),
      drawer: Drawer(
        backgroundColor: Color.fromARGB(213, 16, 43, 24),
        child: Column(
          children: [
            SizedBox(height: 20),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => HomeScreen()),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Icon(Icons.home, color: Colors.white),
                    SizedBox(width: 10),
                    Text(
                      "Home",
                      style: TextStyle(color: Colors.white, fontSize: 20),
                    ),
                  ],
                ),
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Profile()),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Icon(Icons.person, color: Colors.white),
                    SizedBox(width: 10),
                    Text(
                      "Profile",
                      style: TextStyle(color: Colors.white, fontSize: 20),
                    ),
                  ],
                ),
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => NotificationScreen()),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Icon(Icons.notifications, color: Colors.white),
                    SizedBox(width: 10),
                    Text(
                      "Notifications",
                      style: TextStyle(color: Colors.white, fontSize: 20),
                    ),
                  ],
                ),
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => UsersScreen()),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Icon(Icons.chat_outlined, color: Colors.white),
                    SizedBox(width: 10),
                    Text(
                      "Chats",
                      style: TextStyle(color: Colors.white, fontSize: 20),
                    ),
                  ],
                ),
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => FavouritesScreen()),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Icon(Icons.favorite_border, color: Colors.white),
                    SizedBox(width: 10),
                    Text(
                      "Favourites",
                      style: TextStyle(color: Colors.white, fontSize: 20),
                    ),
                  ],
                ),
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ContactUs()),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Icon(Icons.phone, color: Colors.white),
                    SizedBox(width: 10),
                    Text(
                      "Contact us",
                      style: TextStyle(color: Colors.white, fontSize: 20),
                    ),
                  ],
                ),
              ),
            ),

            TextButton(
              onPressed: () {
                signOut(context);
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.white),
                    SizedBox(width: 10),
                    Text(
                      "Logout",
                      style: TextStyle(color: Colors.white, fontSize: 20),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      body: Column(
        //mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              children: [
                Builder(
                  builder: (context) {
                    return IconButton(
                      onPressed: () {
                        Scaffold.of(context).openDrawer();
                      },
                      icon: Icon(
                        Icons.menu,
                        color: Color.fromARGB(213, 16, 43, 24),
                      ),
                    );
                  },
                ),
                SizedBox(width: 90),
                Center(
                  child: Text(
                    "UnitUs",
                    style: TextStyle(
                      color: const Color.fromARGB(213, 16, 43, 24),
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder(
              stream: FirebaseDatabase.instance.ref('posts').onValue,
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
                  final data = Map<String, dynamic>.from(
                    snapshot.data!.snapshot.value as Map,
                  );
                  final posts =
                      data.values
                          .map((e) => Map<String, dynamic>.from(e))
                          .toList();

                  for (var post in posts) {
                    print(post.values);
                  }
                  return ListView.builder(
                    itemCount: posts.length,
                    itemBuilder: (context, index) {
                      return Card(
                        color: const Color.fromARGB(255, 237, 245, 240),
                        margin: EdgeInsets.all(10),
                        child: Padding(
                          padding: EdgeInsets.all(15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    posts[index]["username"],
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder:
                                            (context) => SimpleDialog(
                                              children: [
                                                SimpleDialogOption(
                                                  child: Row(
                                                    children: [
                                                      Icon(Icons.delete),
                                                      Text("Delete"),
                                                    ],
                                                  ),
                                                  onPressed: () {
                                                    delete_post(
                                                      posts[index]["post id"],
                                                    );
                                                  },
                                                ),
                                                SimpleDialogOption(
                                                  child: Row(
                                                    children: [
                                                      Icon(Icons.edit),
                                                      Text("Edit"),
                                                    ],
                                                  ),
                                                  onPressed: () {
                                                    showDialog(
                                                      context: context,
                                                      builder: (context) {
                                                        return AlertDialog(
                                                          title: Text(
                                                            "Edit Post",
                                                          ),
                                                          content: Column(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              TextField(
                                                                controller:
                                                                    newTitleCont,
                                                                decoration:
                                                                    InputDecoration(
                                                                      labelText:
                                                                          "Title",
                                                                    ),
                                                              ),
                                                              TextField(
                                                                controller:
                                                                    newBodyCont,
                                                                decoration:
                                                                    InputDecoration(
                                                                      labelText:
                                                                          "Body",
                                                                    ),
                                                              ),
                                                            ],
                                                          ),
                                                          actions: [
                                                            TextButton(
                                                              onPressed: () {
                                                                update_post(
                                                                  posts[index]["post id"],
                                                                  newTitleCont
                                                                      .text,
                                                                  newBodyCont
                                                                      .text,
                                                                );
                                                                Navigator.pop(
                                                                  context,
                                                                );
                                                              },
                                                              child: Text(
                                                                "Update",
                                                              ),
                                                            ),
                                                          ],
                                                        );
                                                      },
                                                    );
                                                  },
                                                ),
                                              ],
                                            ),
                                      );
                                    },
                                    icon: Icon(Icons.more_vert_rounded),
                                  ),
                                ],
                              ),
                              Text(
                                _formatTimestamp(posts[index]["time"]),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                posts[index]["post title"],
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(posts[index]["post body"]),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      likedPostIds.contains(
                                            posts[index]["post id"],
                                          )
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color:
                                          likedPostIds.contains(
                                                posts[index]["post id"],
                                              )
                                              ? Colors.red
                                              : Colors.grey,
                                    ),
                                    onPressed: () {
                                      onLikePressed(
                                        posts[index]["post id"],
                                        posts[index]["username"],
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                } else {
                  return Center(child: Text("No posts yet."));
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
