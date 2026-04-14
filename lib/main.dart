import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'fcm_service.dart';
import 'firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint('Background message ID: ${message.messageId}');
  debugPrint('Background message data: ${jsonEncode(message.data)}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FCM Lab App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FCMService _fcmService = FCMService();

  String statusText = 'Waiting for a cloud message';
  String handlerText = 'No handler used yet';
  String tokenText = 'Token not loaded yet';
  String currentAsset = 'default';
  Color cardColor = Colors.grey.shade200;

  @override
  void initState() {
    super.initState();
    _initializeMessaging();
  }

  Future<void> _initializeMessaging() async {
    await _fcmService.initialize(
      onData: (RemoteMessage message, String source) {
        _handleIncomingMessage(message, source);
      },
    );

    final String? token = await _fcmService.getToken();

    if (!mounted) return;

    setState(() {
      tokenText = token ?? 'Token is null';
    });
  }

  void _handleIncomingMessage(RemoteMessage message, String source) {
    final String title =
        message.notification?.title ??
        message.data['title'] ??
        'Payload received';

    final String asset = message.data['asset'] ?? 'default';
    final String action = message.data['action'] ?? 'none';

    Color nextColor = Colors.grey.shade200;

    if (action == 'show_animation') {
      nextColor = Colors.orange.shade100;
    } else if (action == 'success') {
      nextColor = Colors.green.shade100;
    } else if (action == 'warning') {
      nextColor = Colors.yellow.shade100;
    }

    setState(() {
      statusText = title;
      handlerText = 'Last handler: $source';
      currentAsset = asset;
      cardColor = nextColor;
    });
  }

  void _resetUI() {
    setState(() {
      statusText = 'Waiting for a cloud message';
      handlerText = 'No handler used yet';
      currentAsset = 'default';
      cardColor = Colors.grey.shade200;
    });
  }

  @override
  Widget build(BuildContext context) {
    final String imagePath = 'assets/images/$currentAsset.png';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Cloud Messaging'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Card(
              color: cardColor,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Status',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      statusText,
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      handlerText,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'Current Asset',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 220,
                      child: Image.asset(
                        imagePath,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                            child: Text(
                              'Image not found.\nCheck assets/images folder and pubspec.yaml.',
                              textAlign: TextAlign.center,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Image path: $imagePath'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'FCM Token',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SelectableText(tokenText),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _resetUI,
              child: const Text('Reset UI'),
            ),
          ],
        ),
      ),
    );
  }
}