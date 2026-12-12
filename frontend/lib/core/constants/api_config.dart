import 'package:flutter/foundation.dart';

/// ──────────────────────────────────────────────────────────────────────────
/// Centralized API configuration for NeuraSync.
///
/// HOW TO USE FOR DEMO / PRESENTATION:
///   1. Run your backend:  uvicorn main:app --host 0.0.0.0 --port 8000
///   2. Run localtunnel:   npx localtunnel --port 8000
///   3. Copy the URL it gives you (e.g. https://bright-tiger-42.loca.lt)
///   4. Paste it below in [_tunnelUrl] and set [useTunnel = true]
///   5. Rebuild the Flutter app → the other person's phone will connect!
/// ──────────────────────────────────────────────────────────────────────────
class ApiConfig {
  ApiConfig._(); // prevent instantiation

  // ─── TOGGLE THIS FOR DEMO ──────────────────────────────────────────────
  /// Set to `true` when you want the app to connect through a public tunnel
  /// (localtunnel / ngrok) so that anyone with the APK can reach your laptop.
  static const bool useTunnel = false;

  /// Paste your tunnel URL here (no trailing slash).
  /// Example: 'https://bright-tiger-42.loca.lt'
  static const String _tunnelUrl = 'https://rotten-yaks-shop.loca.lt';
  // ──────────────────────────────────────────────────────────────────────

  /// The base URL (scheme + host + port, NO trailing slash, NO path).
  /// Used by all services to prefix their API calls.
  static String get baseUrl {
    if (useTunnel) return _tunnelUrl;
    // Flutter web runs in the same browser → localhost works
    if (kIsWeb) return 'http://localhost:8000';
    // Android emulator uses 10.0.2.2 to reach host machine
    return 'http://10.0.2.2:8000';
  }

  /// Convenience: baseUrl + /api/v1
  static String get apiV1 => '$baseUrl/api/v1';

  /// WebSocket URL derived from [baseUrl].
  static String get wsUrl {
    final uri = Uri.parse(baseUrl);
    final wsScheme = uri.scheme == 'https' ? 'wss' : 'ws';
    final portPart = uri.hasPort ? ':${uri.port}' : '';
    return '$wsScheme://${uri.host}$portPart/api/v1/realtime/ws';
  }

  /// Extra headers required when using localtunnel.
  /// Localtunnel shows an HTML interstitial page on first request
  /// unless this header is present — which breaks JSON API calls.
  static Map<String, String> get tunnelHeaders {
    if (!useTunnel) return {};
    return {'Bypass-Tunnel-Reminder': 'true'};
  }
}

