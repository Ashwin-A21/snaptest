import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'package:flutter_new_app/main.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _room = 'global';
  String _uid = '';
  String? _target;
  String? _friendName;
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _docs = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _uid = prefs.getString('user_id') ?? '';
    _friendName = prefs.getString('friend_name');
    _room = 'global';
    _sub = FirebaseFirestore.instance
        .collection('rooms')
        .doc(_room)
        .collection('messages')
        .orderBy('time')
        .snapshots()
        .listen((snap) {
      setState(() {
        _docs = snap.docs;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _sub?.cancel();
    super.dispose();
  }

  Future<void> sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    await FirebaseFirestore.instance
        .collection('rooms')
        .doc(_room)
        .collection('messages')
        .add({
      'text': text,
      'time': FieldValue.serverTimestamp(),
      'from': _uid,
      'expiresAt': DateTime.now().add(const Duration(hours: 24)).millisecondsSinceEpoch,
    });
  }

  String _formatTime(Timestamp? t) {
    if (t == null) return '';
    return DateFormat('h:mm a').format(t.toDate());
  }

  @override
  Widget build(BuildContext context) {
    final friendTitle = _friendName ?? _target ?? '';
    return Scaffold(
      appBar: AppBar(
        title: Text(friendTitle.isNotEmpty ? friendTitle : (_room.startsWith('dm_') ? 'Direct Message' : 'Chat')),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: () async {
              final controller = TextEditingController();
              final target = await showDialog<String>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Chat with user'),
                  content: TextField(controller: controller, decoration: const InputDecoration(hintText: 'Target UID')),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                    TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Open')),
                  ],
                ),
              );
              if (target != null && target.isNotEmpty) {
                _target = target;
                final ids = [_uid, _target!];
                ids.sort();
                _room = 'dm_${ids[0]}_${ids[1]}';
                _sub?.cancel();
                _sub = FirebaseFirestore.instance
                    .collection('rooms')
                    .doc(_room)
                    .collection('messages')
                    .orderBy('time')
                    .snapshots()
                    .listen((snap) {
                  setState(() {
                    _docs = snap.docs;
                  });
                });
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Opened DM with $target')));
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.vibration),
            onPressed: () async {
              final controller = TextEditingController();
              final target = await showDialog<String>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Nudge user'),
                  content: TextField(controller: controller, decoration: const InputDecoration(hintText: 'Target UID')),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                    TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Send')),
                  ],
                ),
              );
              if (target != null && target.isNotEmpty) {
                await Realtime.sendNudge(target);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nudge sent')));
              }
            },
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _docs.length,
              itemBuilder: (ctx, i) {
                final d = _docs[i].data();
                final isMe = d['from'] == _uid;
                final expires = (d['expiresAt'] ?? 0) as int;
                if (DateTime.now().millisecondsSinceEpoch > expires) {
                  return const SizedBox.shrink();
                }
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.blue : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d['text'] ?? '', style: TextStyle(color: isMe ? Colors.white : Colors.black)),
                        const SizedBox(height: 4),
                        Text(_formatTime(d['time'] as Timestamp?), style: TextStyle(color: isMe ? Colors.white70 : Colors.black54, fontSize: 11)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Divider(height: 1),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            color: Colors.grey[100],
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration.collapsed(hintText: 'Type a message'),
                  ),
                ),
                IconButton(icon: const Icon(Icons.send), onPressed: sendMessage),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
