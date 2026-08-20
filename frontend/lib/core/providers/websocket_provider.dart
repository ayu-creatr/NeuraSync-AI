import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/websocket_service.dart';

final webSocketServiceProvider = Provider<WebSocketService>((ref) {
  final service = WebSocketService();
  service.connect(); // Auto-start connection on initialization
  
  ref.onDispose(() {
    service.dispose();
  });
  
  return service;
});

final webSocketStatusProvider = StreamProvider<ConnectionStatus>((ref) {
  final service = ref.watch(webSocketServiceProvider);
  return service.statusStream;
});
