import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ServerConfig {
  // Global dynamic server configurations shared between all screens
  static String serverIp = '10.9.190.79';
  static String serverPort = '5000';
  
  static String get baseUrl => 'http://$serverIp:$serverPort';

  /// Performs concurrent dynamic pairing:
  /// 1. Listens for local network UDP broadcasts (zero-config pair).
  /// 2. Concurrent HTTP health checks (fallback/loopback).
  static Future<String?> discoverActiveServer() async {
    // Phase 1: Try UDP Discovery first (extremely fast zero-config for physical phones)
    try {
      final String? udpDiscoveredIp = await _listenForUdpBroadcast();
      if (udpDiscoveredIp != null) {
        serverIp = udpDiscoveredIp;
        serverPort = '5000';
        print('📡 [UDP Discovery] Successfully discovered backend IP: $baseUrl');
        return baseUrl;
      }
    } catch (e) {
      print('⚠️ [UDP Discovery] Listener error: $e');
    }

    // Phase 2: Parallel HTTP Probes (Standard loopback candidates & configured IP)
    final List<String> candidates = [
      'http://$serverIp:$serverPort',
      'http://127.0.0.1:5000',
      'http://localhost:5000',
      'http://10.0.2.2:5000',
    ].toSet().toList(); // Ensure unique candidates

    try {
      final List<Future<String?>> probes = candidates.map((candidate) async {
        try {
          final response = await http
              .get(Uri.parse('$candidate/ping'))
              .timeout(const Duration(milliseconds: 1500));

          if (response.statusCode == 200) {
            return candidate;
          }
        } catch (_) {
          // Ignore individual timeouts/failures
        }
        return null;
      }).toList();

      final List<String?> results = await Future.wait(probes);

      // Select first responsive candidate
      for (final result in results) {
        if (result != null) {
          final uri = Uri.parse(result);
          serverIp = uri.host;
          serverPort = uri.port.toString();
          print('✅ [HTTP Probing] Discovered active backend at: $baseUrl');
          return result;
        }
      }
    } catch (_) {}
    
    return null;
  }

  /// Listens on UDP port 50012 for the Flask backend broadcast.
  static Future<String?> _listenForUdpBroadcast() async {
    RawDatagramSocket? socket;
    try {
      socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 50012);
      socket.broadcastEnabled = true;
      
      String? discoveredIp;
      final DateTime startTime = DateTime.now();

      // Listen for up to 1.5 seconds
      while (DateTime.now().difference(startTime).inMilliseconds < 1500 && discoveredIp == null) {
        await Future.delayed(const Duration(milliseconds: 100));
        final Datagram? dg = socket.receive();
        if (dg != null) {
          final message = utf8.decode(dg.data).trim();
          if (message.startsWith('semantix-backend-ping:')) {
            discoveredIp = dg.address.address;
            break;
          }
        }
      }
      return discoveredIp;
    } finally {
      socket?.close();
    }
  }
}
