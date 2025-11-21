import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_new_app/Screens/chat.dart';
import 'package:flutter_new_app/Screens/spalash%20screen.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'Models/CARDNOT.dart';
import 'Models/chat.dart';
import 'Screens/FRIENDPROFILE.dart';
import 'Screens/chat.dart' hide ChatmScreen;
import 'Screens/chatsc.dart';
import 'Screens/contacts_screen.dart';
import 'Screens/flutterstories.dart';
import 'Screens/homepage.dart';
import 'Screens/mainsettingscreen.dart';
import 'Screens/profilesettingsscreen.dart';
import 'Models/message_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await Hive.initFlutter();
  Hive.registerAdapter(MessageModelAdapter());
  await Hive.openBox<MessageModel>('messages');
  await Realtime.initFromStorage();
  await _initMessaging();
  runApp(const MyApp());
}

/// Main application widget.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<UserProfile>(
          create: (_) => UserProfile(
            name: 'Uday Chetan',
            profileImageAsset: 'assets/images/snicker.jpg',
            avatarImageAsset: 'assets/images/snicker.jpg',
          ),
        ),
        ChangeNotifierProvider<SettingsData>(
          create: (_) => SettingsData(
            removeFriendText: 'Remove Akhil Frnd',
            chatSettingTitle: 'Chat Setting',
            chatSubSettings: [
              '1. Last seen (on and off)',
              '2. Online (on and off)',
              '3. Block screenshot',
              '4. Font size',
              '5. Enter key sends',
              '6. Media visibility',
            ],
            statusTitle: 'Status',
            statusSubSettings: [
              '1. Block Screenshot',
            ],
          ),
        ),
        ChangeNotifierProvider<UserProfileData>(
          create: (_) => UserProfileData(
            name: 'Uday Chetan',
            username: '@uday_chetan',
            phoneNumber: '9611265213',
            email: 'uchandra@gmail.com',
            birthday: '50/60/1230',
            verificationId: 'not verified',
          ),
        ),
        ChangeNotifierProvider<RelationshipData>(
          create: (_) => RelationshipData(

          ),
        ),

        ChangeNotifierProvider<frndSettingsData>(
          create: (_) => frndSettingsData(
            removeFriendText: 'Remove Akhil Frnd',
            chatSettingTitle: 'Chat Setting',
            chatSubSettings: [
              '1. Last seen (on and off)',
              '2. Online (on and off)',
              '3. Block screenshot',
              '4. Font size',
              '5. Enter key sends',
              '6. Media visibility',
            ],
            statusTitle: 'Status',
            statusSubSettings: [
              '1. Block Screenshot',
            ],
          ),
        ),


        ChangeNotifierProvider<UserFRNDProfile>(
          create: (_) => UserFRNDProfile(name: 'akhil frnd', profileImageAsset: 'assets/images/frnd.jpg, ', avatarImageAsset: 'assets/images/frnd.jpg'

          ),
        ),


        ChangeNotifierProvider<ChatScreenData>(
          create: (_) => ChatScreenData(

          ),
        ),


        ChangeNotifierProvider<ChatData>(
          create: (_) => ChatData(

          ),
        ),

        ChangeNotifierProvider<ChatScreenData>(
          create: (_) => ChatScreenData(

          ),
        ),
      ],
      child: MaterialApp(
        title: 'Venma',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 0,
          ),
          scaffoldBackgroundColor: Colors.grey[100],
        ),
        home:  SplashScreen(),
      ),
    );
  }
}

class Realtime {
  static IO.Socket? _socket;
  static String? _base;
  static String get baseUrl => _base ?? ('${_host()}:3000');

  static String _host() {
    if (kIsWeb) return 'http://localhost';
    return Platform.isAndroid ? 'http://192.168.2.93' : 'http://localhost';
  }

  static Future<void> ensureBase() async {
    if (_base != null) return;
    final host = _host();
    for (final port in [3000, 5000, 5001]) {
      final url = Uri.parse('$host:$port/api/health');
      try {
        final resp = await http.get(url).timeout(const Duration(seconds: 2));
        if (resp.statusCode == 200) {
          _base = '$host:$port';
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('api_base', _base!);
          return;
        }
      } catch (_) {}
    }
    _base = '$host:3000';
  }

  static Future<void> initFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    _base = prefs.getString('api_base');
    await ensureBase();
    if (userId != null && userId.isNotEmpty) {
      await connect(userId);
    }
  }

  static Future<void> connect(String userId) async {
    try {
      _socket?.dispose();
      await ensureBase();
      _socket = IO.io(baseUrl, IO.OptionBuilder().setTransports(['websocket']).disableAutoConnect().build());
      _socket!.onConnect((_) {
        _socket!.emit('join', userId);
      });
      _socket!.on('pinch', (data) async {});
      _socket!.on('pinch:block', (data) {
        // Optional: show a toast/snackbar via a global key
      });
      _socket!.connect();
      await _listenForNudges(userId);
    } catch (_) {}
  }

  static void sendPinch(String toUserId, String fromUserId) {
    _socket?.emit('pinch', {'toUserId': toUserId, 'fromUserId': fromUserId});
  }

  static Future<void> _listenForNudges(String uid) async {
    try {
      FirebaseFirestore.instance.collection('nudges').doc(uid).snapshots().listen((snap) async {
        final data = snap.data();
        if (data == null) return;
        final ts = (data['ts'] ?? 0) as int;
        final now = DateTime.now().millisecondsSinceEpoch;
        if (now - ts < 5000) {
          HapticFeedback.vibrate();
        }
      });
    } catch (_) {}
  }
  static Future<void> sendNudge(String targetUid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final from = prefs.getString('user_id') ?? '';
      await FirebaseFirestore.instance.collection('nudges').doc(targetUid).set({
        'from': from,
        'ts': DateTime.now().millisecondsSinceEpoch,
      }, SetOptions(merge: true));
    } catch (_) {}
  }
}

Future<void> _initMessaging() async {
  final messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();
  final token = await messaging.getToken();
  final prefs = await SharedPreferences.getInstance();
  final uid = prefs.getString('user_id') ?? '';
  if (uid.isNotEmpty && token != null) {
    await FirebaseFirestore.instance.collection('users').doc(uid).set({'fcmToken': token}, SetOptions(merge: true));
  }
}
