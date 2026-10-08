import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:audioplayers/audioplayers.dart';
import '../api.dart';

class AuthState extends ChangeNotifier {
  Map<String, dynamic>? user;
  bool _loading = true;
  IO.Socket? _socket;
  final AudioPlayer _player = AudioPlayer();

  bool get isLoading => _loading;
  bool get isLoggedIn => user != null;
  String? get role => user?['role'];
  bool get isCustomer => role == 'CUSTOMER';
  bool get isOwner => role == 'OWNER';
  bool get isAdmin => role == 'ADMIN';

  // ---------- BOOTSTRAP ----------
  Future<void> bootstrap() async {
    _loading = true;
    notifyListeners();

    await Api.loadToken();

    if (Api.token != null) {
      try {
        user = await Api.get('/auth/me');
        _connectSocket();
      } catch (_) {
        await Api.saveToken(null);
        user = null;
      }
    }

    _loading = false;
    notifyListeners();
  }

  // ---------- AUTH ----------
  Future<void> login(String email, String password) async {
    final r = await Api.post('/auth/login', {
      'email': email,
      'password': password,
    });
    await Api.saveToken(r['token']);
    user = r['user'];
    _connectSocket();
    notifyListeners();
  }

  Future<void> register(Map<String, dynamic> body) async {
    final r = await Api.post('/auth/register', body);
    await Api.saveToken(r['token']);
    user = r['user'];
    _connectSocket();
    notifyListeners();
  }

  Future<void> logout() async {
    _disconnectSocket();
    await Api.saveToken(null);
    user = null;
    notifyListeners();
  }

  // ---------- SOCKET ----------
  void _connectSocket() {
    if (user == null) return;
    _disconnectSocket();

    try {
      _socket = IO.io(
        Api.base,
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .build(),
      );

      _socket!.connect();

      // On connect, join the user's personal room so notifications
      // from any conversation reach this device.
      _socket!.onConnect((_) {
        final userId = user?['id'];
        if (userId != null) {
          _socket!.emit('join', 'user:$userId');
        }
      });

      // Chat messages arrive in conversation rooms (handled by ChatScreen).
      // Personal notifications arrive here.
      _socket!.on('notify', (data) async {
        try {
          await _player.play(AssetSource('sounds/notify.wav'));
        } catch (e) {
          debugPrint('[AuthState] sound play failed: $e');
        }
        // Trigger any listeners (e.g., a badge rebuild if you add one later).
        notifyListeners();
      });

      _socket!.onDisconnect((_) {
        debugPrint('[AuthState] socket disconnected');
      });

      _socket!.onConnectError((err) {
        debugPrint('[AuthState] socket connect error: $err');
      });
    } catch (e) {
      debugPrint('[AuthState] socket init failed: $e');
    }
  }

  void _disconnectSocket() {
    try {
      _socket?.dispose();
    } catch (_) {}
    _socket = null;
  }

  @override
  void dispose() {
    _disconnectSocket();
    _player.dispose();
    super.dispose();
  }
}