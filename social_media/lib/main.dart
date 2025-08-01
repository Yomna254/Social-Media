import 'package:flutter/material.dart';
import 'package:social_media/screens/splach_screen.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // Optionally save to Realtime DB here
}

void _saveNotificationToDatabase(RemoteMessage message) {
  DatabaseReference notiRef =
      FirebaseDatabase.instance.ref().child("notifications").push();
  notiRef.set({
    "title": message.notification?.title ?? "No title",
    "body": message.notification?.body ?? "No body",
    "timestamp": DateTime.now().toIso8601String(),
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: "AIzaSyAOES1EPwMfekPY4A3LekwrbkKBfUBOkkU",
      appId: "1:326246022252:android:34b3e220e819fcbd612c49",
      messagingSenderId: "326246022252",
      projectId: "social-media-57c98",
      databaseURL: "https://social-media-57c98-default-rtdb.firebaseio.com/",
    ),
  );

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  AwesomeNotifications().initialize(null, [
    NotificationChannel(
      channelKey: "channelKey",
      channelName: "channelName",
      channelDescription: "channelDescription",
    ),
  ]);

  await AwesomeNotifications().isNotificationAllowed().then((isAllowed) {
    if (!isAllowed) {
      AwesomeNotifications().requestPermissionToSendNotifications();
    }
  });

  String? fcmToken = await FirebaseMessaging.instance.getToken();
  print("FCM Token: $fcmToken");

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    _showNotification(
      message.notification?.title ?? "No title",
      message.notification?.body ?? "No body",
    );
    _saveNotificationToDatabase(message);
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print("Opened app from notification: ${message.notification?.title}");
  });

  runApp(MyApp());
}

void _showNotification(String title, String body) {
  AwesomeNotifications().createNotification(
    content: NotificationContent(
      id: 1,
      channelKey: "channelKey",
      title: title,
      body: body,
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: SplachScreen());
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,

        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}
