import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:social_media/screens/home_screen.dart';
import 'package:social_media/screens/loginWithPhone.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  void loginWithEmail() async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: emailController.text,
        password: passwordController.text,
      );

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
      );

      await saveLoginState();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Login failed: $e")));
    }
  }

  // Save login state with SharedPreferences
  Future<void> saveLoginState() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String uid = FirebaseAuth.instance.currentUser!.uid;
    prefs.setBool('isLoggedIn', true);
    prefs.setString('uid', FirebaseAuth.instance.currentUser!.uid);
    print("successful operation");
    DatabaseReference ref = FirebaseDatabase.instance.ref("users/$uid");
    print("successful operation get uid");
    DatabaseEvent event = await ref.once();
    Map userData = (event.snapshot.value as Map);
    print("successful operation222");
    print("user data: $userData");
    await prefs.setString('name', userData['name']);
    print("username : ${userData["name"]}");
  }

  void signInWithGoogle(BuildContext context) async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Sign-in canceled by user")));
        return;
      }

      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await _auth.signInWithCredential(credential);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Google Sign-In Successful!")));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Google Sign-In Failed: ${e.toString()}")),
      );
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
          "Sign in",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 28,
            color: const Color.fromARGB(216, 14, 68, 31),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: passwordController,
                decoration: InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 30),
              const Divider(),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Color.fromARGB(
                    216,
                    14,
                    68,
                    31,
                  ), // Text & icon color
                  side: const BorderSide(
                    color: Color.fromARGB(216, 14, 68, 31),
                  ), // Border
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      9,
                    ), // Optional: rounded corners
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => Loginwithphone()),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.phone, color: Color.fromARGB(216, 14, 68, 31)),

                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        "Login with number",
                        style: TextStyle(
                          color: Color.fromARGB(216, 14, 68, 31),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 15),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Color.fromARGB(
                    216,
                    14,
                    68,
                    31,
                  ), // Text & icon color
                  side: const BorderSide(
                    color: Color.fromARGB(216, 14, 68, 31),
                  ), // Border
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      9,
                    ), // Optional: rounded corners
                  ),
                ),
                onPressed: (){
                  signInWithGoogle(context);
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Login with Google",
                      style: TextStyle(color: Color.fromARGB(216, 14, 68, 31)),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 60),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromARGB(216, 14, 68, 31),
                  foregroundColor: Colors.white, // Text & icon color
                  side: const BorderSide(
                    color: Color.fromARGB(216, 14, 68, 31),
                  ), // Border
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      9,
                    ), // Optional: rounded corners
                  ),
                ),
                onPressed: loginWithEmail,
                child: const Text(
                  "Next",
                  style: TextStyle(color: Colors.white, fontSize: 28),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
