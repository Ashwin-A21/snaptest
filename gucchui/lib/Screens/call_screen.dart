import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:share_plus/share_plus.dart';

class CallScreen extends StatefulWidget {
  final bool isVideo;
  final bool isCaller;
  final String? roomId;
  const CallScreen({super.key, required this.isVideo, required this.isCaller, this.roomId});

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  final _localRenderer = RTCVideoRenderer();
  final _remoteRenderer = RTCVideoRenderer();
  RTCPeerConnection? _pc;
  MediaStream? _localStream;
  Timer? _pollTimer;
  String _roomId = const Uuid().v4();
  bool _connected = false;
  bool _ended = false;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _roomSub;

  @override
  void initState() {
    super.initState();
    _roomId = widget.roomId ?? _roomId;
    _init();
  }

  Future<void> _init() async {
    await _localRenderer.initialize();
    await _remoteRenderer.initialize();
    if (widget.isCaller) {
      await _createRoom();
      await _startLocalMedia();
      await _createOffer();
      _startFirestoreListeners();
    } else {
      await _startLocalMedia();
      _startFirestoreListeners(joiner: true);
    }
  }

  Future<void> _startLocalMedia() async {
    final mediaConstraints = {
      'audio': true,
      'video': widget.isVideo ? {'facingMode': 'user'} : false,
    };
    _localStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
    _localRenderer.srcObject = _localStream;
  }

  Future<RTCPeerConnection> _createPeer() async {
    List<dynamic> servers = [
      {'urls': 'stun:stun.l.google.com:19302'},
    ];
    try {
      final doc = await FirebaseFirestore.instance.collection('config').doc('webrtc').get();
      final data = doc.data();
      final s = data?['iceServers'];
      if (s is List) servers = s;
    } catch (_) {}
    final config = { 'iceServers': servers };
    final pc = await createPeerConnection(config);
    _localStream?.getTracks().forEach((t) => pc.addTrack(t, _localStream!));
    pc.onIceCandidate = (candidate) {
      FirebaseFirestore.instance.collection('rooms').doc(_roomId).set({
        'candidates': FieldValue.arrayUnion([
          {
            'candidate': candidate.candidate,
            'sdpMid': candidate.sdpMid,
            'sdpMLineIndex': candidate.sdpMLineIndex,
          }
        ])
      }, SetOptions(merge: true));
    };
    pc.onTrack = (event) {
      if (event.streams.isNotEmpty) {
        _remoteRenderer.srcObject = event.streams[0];
      }
    };
    return pc;
  }

  Future<void> _createRoom() async {
    await FirebaseFirestore.instance.collection('rooms').doc(_roomId).set({
      'offer': null,
      'answer': null,
      'candidates': [],
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> _createOffer() async {
    _pc = await _createPeer();
    final offer = await _pc!.createOffer();
    await _pc!.setLocalDescription(offer);
    await FirebaseFirestore.instance.collection('rooms').doc(_roomId).set({
      'offer': offer.sdp
    }, SetOptions(merge: true));
  }

  Future<void> _answerOffer(String sdp) async {
    _pc = await _createPeer();
    await _pc!.setRemoteDescription(RTCSessionDescription(sdp, 'offer'));
    final answer = await _pc!.createAnswer();
    await _pc!.setLocalDescription(answer);
    await FirebaseFirestore.instance.collection('rooms').doc(_roomId).set({
      'answer': answer.sdp
    }, SetOptions(merge: true));
  }

  void _startFirestoreListeners({bool joiner = false}) {
    _roomSub?.cancel();
    _roomSub = FirebaseFirestore.instance.collection('rooms').doc(_roomId).snapshots().listen((snap) async {
      final data = snap.data();
      if (data == null || _ended) return;
      final offer = data['offer'];
      final answer = data['answer'];
      final candidates = (data['candidates'] ?? []) as List<dynamic>;
      if (joiner && offer is String && _pc == null) {
        await _answerOffer(offer);
      }
      if (!joiner && answer is String && !_connected) {
        await _pc?.setRemoteDescription(RTCSessionDescription(answer, 'answer'));
        _connected = true;
      }
      for (final c in candidates) {
        if (c is Map<String, dynamic>) {
          final ice = RTCIceCandidate(c['candidate']?.toString() ?? '', c['sdpMid']?.toString(), c['sdpMLineIndex'] is int ? c['sdpMLineIndex'] as int : 0);
          await _pc?.addCandidate(ice);
        }
      }
    });
  }

  @override
  void dispose() {
    _ended = true;
    _pollTimer?.cancel();
    _roomSub?.cancel();
    _localStream?.getTracks().forEach((t) => t.stop());
    _pc?.close();
    _localRenderer.dispose();
    _remoteRenderer.dispose();
    super.dispose();
  }

  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.isVideo ? 'Video Call' : 'Voice Call'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.link, color: Colors.white),
            onPressed: () {
              Share.share('Join my call room: $_roomId');
            },
          ),
          IconButton(
            icon: const Icon(Icons.call_end, color: Colors.red),
            onPressed: () => Navigator.pop(context),
          )
        ],
      ),
      body: Center(
        child: widget.isVideo
            ? Column(
                children: [
                  Expanded(child: RTCVideoView(_remoteRenderer)),
                  SizedBox(height: 8),
                  SizedBox(height: 160, child: RTCVideoView(_localRenderer, mirror: true)),
                ],
              )
            : const Icon(Icons.call, color: Colors.white, size: 64),
      ),
    );
  }
}
