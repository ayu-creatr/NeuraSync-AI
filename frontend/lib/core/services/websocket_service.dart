import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

enum ConnectionStatus { connecting, connected, disconnected }

class WebSocketService {
  String get _baseUrl {
    if (kIsWeb) {
      // Use localhost when running on Chrome/Web
      return 'ws://localhost:8000/api/v1/realtime/ws';
    }
    // Use 10.0.2.2 for Android emulator loopback
    return 'ws://10.0.2.2:8000/api/v1/realtime/ws';
  }

  WebSocketChannel? _channel;
  ConnectionStatus _status = ConnectionStatus.disconnected;
  final _statusController = StreamController<ConnectionStatus>.broadcast();
  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  
  Timer? _reconnectTimer;
  Timer? _heartbeatTimer;
  int _reconnectDelay = 2; // Initial delay in seconds
  bool _shouldReconnect = true;
  final String _clientId = 'client-${DateTime.now().millisecondsSinceEpoch}';

  Stream<ConnectionStatus> get statusStream => _statusController.stream;
  Stream<Map<String, dynamic>> get messageStream => _messageController.stream;
  ConnectionStatus get currentStatus => _status;

  Future<void> connect() async {
    if (_status == ConnectionStatus.connected || _status == ConnectionStatus.connecting) return;

    _shouldReconnect = true;
    _updateStatus(ConnectionStatus.connecting);

    try {
      final wsUrl = '$_baseUrl/$_clientId';
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      
      // Wait for connection to be ready (cross-platform compatible)
      await _channel!.ready.timeout(const Duration(seconds: 5));
      
      _updateStatus(ConnectionStatus.connected);
      _reconnectDelay = 2; // reset backoff on success

      _startHeartbeat();

      _channel!.stream.listen(
        (data) {
          try {
            final parsed = jsonDecode(data as String) as Map<String, dynamic>;
            _messageController.add(parsed);
          } catch (_) {
            // ignore bad formats
          }
        },
        onError: (err) {
          _handleDisconnection();
        },
        onDone: () {
          _handleDisconnection();
        },
        cancelOnError: true,
      );
    } catch (e) {
      _handleDisconnection();
    }
  }

  void _updateStatus(ConnectionStatus newStatus) {
    _status = newStatus;
    _statusController.add(newStatus);
  }

  void _handleDisconnection() {
    _updateStatus(ConnectionStatus.disconnected);
    _channel = null;
    _stopHeartbeat();

    if (_shouldReconnect) {
      _reconnectTimer?.cancel();
      _reconnectTimer = Timer(Duration(seconds: _reconnectDelay), () {
        // Exponential backoff capped at 30 seconds
        _reconnectDelay = (_reconnectDelay * 2).clamp(2, 30);
        connect();
      });
    }
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      send({"event": "ping"});
    });
  }

  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
  }

  void send(Map<String, dynamic> message) {
    if (_channel != null && _status == ConnectionStatus.connected) {
      try {
        _channel!.sink.add(jsonEncode(message));
      } catch (_) {
        _handleDisconnection();
      }
    }
  }

  void disconnect() {
    _shouldReconnect = false;
    _reconnectTimer?.cancel();
    _stopHeartbeat();
    _channel?.sink.close();
    _updateStatus(ConnectionStatus.disconnected);
  }

  void dispose() {
    disconnect();
    _statusController.close();
    _messageController.close();
  }
}
