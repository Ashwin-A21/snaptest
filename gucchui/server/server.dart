import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final server = await HttpServer.bind(InternetAddress.anyIPv4, 5000);
  stdout.writeln('Backend running on http://localhost:5000');
  await for (final req in server) {
    _enableCors(req);
    if (req.method == 'OPTIONS') {
      req.response.statusCode = 200;
      await req.response.close();
      continue;
    }
    final path = req.uri.path;
    final method = req.method;
    try {
      if (path == '/api/health' && method == 'GET') {
        _sendJson(req, 200, {'ok': true});
      } else if (path == '/api/register' && method == 'POST') {
        final body = await utf8.decoder.bind(req).join();
        final data = jsonDecode(body) as Map<String, dynamic>;
        final name = (data['name'] ?? '').toString();
        final phone = (data['phone'] ?? '').toString();
        final gender = (data['gender'] ?? '').toString();
        final username = (data['username'] ?? '').toString();
        if (name.isEmpty || phone.isEmpty || username.isEmpty) {
          _sendJson(req, 400, {'error': 'invalid_input'});
          continue;
        }
        final users = await _readUsers();
        Map<String, dynamic>? existing = users.firstWhere(
          (u) => u['phone'] == phone,
          orElse: () => {},
        );
        if (existing.isEmpty) {
          existing = {
            'name': name,
            'phone': phone,
            'gender': gender,
            'username': username,
            'createdAt': DateTime.now().toIso8601String(),
          };
          users.add(existing);
          await _writeUsers(users);
        }
        _sendJson(req, 200, {'success': true, 'user': existing});
      } else if ((path == '/api/otp/send' || path == '/api/auth/send-otp') && method == 'POST') {
        final body = await utf8.decoder.bind(req).join();
        final data = jsonDecode(body) as Map<String, dynamic>;
        final phone = (data['phone'] ?? data['phoneNumber'] ?? '').toString();
        if (phone.isEmpty) {
          _sendJson(req, 400, {'error': 'invalid_phone'});
          continue;
        }
        await _storeOtp(phone, '1234');
        _sendJson(req, 200, {'success': true});
      } else if ((path == '/api/otp/verify' || path == '/api/auth/verify-otp') && method == 'POST') {
        final body = await utf8.decoder.bind(req).join();
        final data = jsonDecode(body) as Map<String, dynamic>;
        final phone = (data['phone'] ?? data['phoneNumber'] ?? '').toString();
        final otp = (data['otp'] ?? '').toString();
        final ok = await _verifyOtp(phone, otp);
        if (!ok) {
          _sendJson(req, 401, {'success': false});
          continue;
        }
        final users = await _readUsers();
        Map<String, dynamic>? user = users.firstWhere(
          (u) => u['phone'] == phone,
          orElse: () => {},
        );
        if (user.isEmpty) {
          user = {
            'phone': phone,
            'createdAt': DateTime.now().toIso8601String(),
          };
          users.add(user);
          await _writeUsers(users);
        }
        _sendJson(req, 200, {
          'success': true,
          'token': phone,
          'user': {'id': phone, ...user},
        });
      } else if (path == '/api/users/profile' && method == 'PUT') {
        final auth = req.headers.value('authorization') ?? '';
        final token = auth.startsWith('Bearer ') ? auth.substring(7) : '';
        final body = await utf8.decoder.bind(req).join();
        final data = jsonDecode(body) as Map<String, dynamic>;
        final name = (data['name'] ?? '').toString();
        final username = (data['username'] ?? '').toString();
        if (token.isEmpty) {
          _sendJson(req, 401, {'error': 'unauthorized'});
          continue;
        }
        final users = await _readUsers();
        for (var i = 0; i < users.length; i++) {
          if (users[i]['phone'] == token) {
            if (name.isNotEmpty) users[i]['name'] = name;
            if (username.isNotEmpty) users[i]['username'] = username;
            await _writeUsers(users);
            _sendJson(req, 200, {'success': true, 'user': users[i]});
            continue;
          }
        }
        _sendJson(req, 404, {'error': 'not_found'});
      } else if (path == '/api/invite/link' && method == 'POST') {
        final auth = req.headers.value('authorization') ?? '';
        final token = auth.startsWith('Bearer ') ? auth.substring(7) : '';
        final ref = token.isNotEmpty ? token : 'guest';
        final url = 'https://example.com/download?ref=$ref';
        _sendJson(req, 200, {'url': url});
      } else if (path == '/api/users' && method == 'GET') {
        final users = await _readUsers();
        _sendJson(req, 200, {'users': users});
      } else if (path == '/api/user' && method == 'GET') {
        final phone = req.uri.queryParameters['phone'] ?? '';
        final users = await _readUsers();
        final user = users.firstWhere(
          (u) => u['phone'] == phone,
          orElse: () => {},
        );
        if (user.isEmpty) {
          _sendJson(req, 404, {'error': 'not_found'});
        } else {
          _sendJson(req, 200, {'user': user});
        }
      } else if (path.startsWith('/api/webrtc')) {
        await _handleWebRtc(req);
      } else {
        _sendJson(req, 404, {'error': 'not_found'});
      }
    } catch (_) {
      _sendJson(req, 500, {'error': 'server_error'});
    }
  }
}

void _enableCors(HttpRequest req) {
  req.response.headers.set('Access-Control-Allow-Origin', '*');
  req.response.headers.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  req.response.headers.set('Access-Control-Allow-Headers', 'Content-Type');
}

void _sendJson(HttpRequest req, int statusCode, Map<String, dynamic> body) async {
  req.response.statusCode = statusCode;
  req.response.headers.set('Content-Type', 'application/json');
  req.response.write(jsonEncode(body));
  await req.response.close();
}

Future<List<Map<String, dynamic>>> _readUsers() async {
  final file = await _ensureFile('server/data/users.json');
  if (!await file.exists()) {
    await file.create(recursive: true);
    await file.writeAsString(jsonEncode([]));
  }
  final content = await file.readAsString();
  final decoded = jsonDecode(content);
  final list = (decoded is List) ? decoded : [];
  return list.cast<Map<String, dynamic>>();
}

Future<void> _writeUsers(List<Map<String, dynamic>> users) async {
  final file = await _ensureFile('server/data/users.json');
  await file.writeAsString(jsonEncode(users));
}

Future<void> _storeOtp(String phone, String otp) async {
  final file = await _ensureFile('server/data/otp.json');
  Map<String, dynamic> store = {};
  if (await file.exists()) {
    final content = await file.readAsString();
    final decoded = jsonDecode(content);
    if (decoded is Map<String, dynamic>) {
      store = decoded;
    }
  }
  store[phone] = otp;
  await file.writeAsString(jsonEncode(store));
}

Future<bool> _verifyOtp(String phone, String otp) async {
  final file = await _ensureFile('server/data/otp.json');
  if (!await file.exists()) return false;
  final content = await file.readAsString();
  final decoded = jsonDecode(content);
  if (decoded is Map<String, dynamic>) {
    return decoded[phone]?.toString() == otp;
  }
  return false;
}

Future<File> _ensureFile(String relativePath) async {
  final file = File(relativePath);
  if (!await file.parent.exists()) {
    await file.parent.create(recursive: true);
  }
  return file;
}

final Map<String, Map<String, dynamic>> _rooms = {};

Future<void> _handleWebRtc(HttpRequest req) async {
  final method = req.method;
  final path = req.uri.path;
  final bodyStr = await utf8.decoder.bind(req).join();
  Map<String, dynamic> data = {};
  if (bodyStr.isNotEmpty) {
    try {
      data = jsonDecode(bodyStr) as Map<String, dynamic>;
    } catch (_) {}
  }

  if (path == '/api/webrtc/create' && method == 'POST') {
    final roomId = (data['roomId'] ?? '').toString();
    if (roomId.isEmpty) {
      _sendJson(req, 400, {'error': 'room_required'});
      return;
    }
    _rooms[roomId] = {
      'offer': null,
      'answer': null,
      'candidates': [],
    };
    _sendJson(req, 200, {'success': true});
    return;
  }

  if (path == '/api/webrtc/offer' && method == 'POST') {
    final roomId = (data['roomId'] ?? '').toString();
    final sdp = data['sdp'];
    final room = _rooms[roomId];
    if (room == null || sdp == null) {
      _sendJson(req, 400, {'error': 'invalid'});
      return;
    }
    room['offer'] = sdp;
    _sendJson(req, 200, {'success': true});
    return;
  }

  if (path == '/api/webrtc/answer' && method == 'POST') {
    final roomId = (data['roomId'] ?? '').toString();
    final sdp = data['sdp'];
    final room = _rooms[roomId];
    if (room == null || sdp == null) {
      _sendJson(req, 400, {'error': 'invalid'});
      return;
    }
    room['answer'] = sdp;
    _sendJson(req, 200, {'success': true});
    return;
  }

  if (path == '/api/webrtc/candidate' && method == 'POST') {
    final roomId = (data['roomId'] ?? '').toString();
    final candidate = data['candidate'];
    final room = _rooms[roomId];
    if (room == null || candidate == null) {
      _sendJson(req, 400, {'error': 'invalid'});
      return;
    }
    (room['candidates'] as List).add(candidate);
    _sendJson(req, 200, {'success': true});
    return;
  }

  if (path == '/api/webrtc/room' && method == 'GET') {
    final roomId = req.uri.queryParameters['roomId'] ?? '';
    final room = _rooms[roomId];
    _sendJson(req, 200, room ?? {'error': 'not_found'});
    return;
  }

  _sendJson(req, 404, {'error': 'not_found'});
}
