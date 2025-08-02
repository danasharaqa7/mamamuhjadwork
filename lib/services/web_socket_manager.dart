// lib/services/web_socket_manager.dart

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
// ⛔️ We will NOT use ApiService.getBaseUrl() anymore for the WebSocket URL
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:muhjaaa/models/message_model.dart';
import 'package:muhjaaa/services/local_storage_service.dart';

class WebSocketManager {
  final LocalStorageService _localStorageService;
  WebSocketChannel? _channel;
  StreamController<Message>? _messageStreamController;

  Stream<Message>? get messages => _messageStreamController?.stream;

  WebSocketManager(this._localStorageService);

  Future<void> connect(int sessionId) async {
    disconnect();

    final token = await _localStorageService.getAccessToken();
    if (token == null) {
      debugPrint("WebSocket Error: No auth token found.");
      return;
    }

    // ✅ --- THE ONLY CHANGE IS HERE --- ✅
    // The WebSocket URI is now hardcoded to your new chat domain,
    // completely independent of the ApiService base URL.
    final wsUri = Uri(
      scheme: 'ws',
      host: 'muhjah.com', // Your new domain for chat
      path: '/ws/chat/session/$sessionId/',
      queryParameters: {'token': token},
    );

    _messageStreamController = StreamController<Message>.broadcast();

    try {
      _channel = WebSocketChannel.connect(wsUri);

      _channel!.stream.listen(
        (data) {
          if (kDebugMode) {
            print("WebSocket Received: $data");
          }
          try {
            final decoded = json.decode(data);

            if (decoded is Map<String, dynamic> &&
                decoded['type'] == 'session_info') {
              debugPrint(
                "WebSocket: Session Info Received: ${decoded['connected_as']}",
              );
            } else if (decoded is Map<String, dynamic>) {
              final message = Message.fromJson(decoded);
              _messageStreamController?.add(message);
            }
          } catch (e) {
            debugPrint("WebSocket Error: Could not parse message. Error: $e");
          }
        },
        onDone: () => debugPrint("WebSocket: Connection closed."),
        onError: (error) {
          debugPrint("WebSocket Error: $error");
          _messageStreamController?.addError('Connection error: $error');
        },
        cancelOnError: true,
      );
    } catch (e) {
      debugPrint("WebSocket: Failed to connect. Error: $e");
      _messageStreamController?.addError('Failed to connect to the server.');
    }
  }

  void sendMessage(String text) {
    if (_channel != null && text.trim().isNotEmpty) {
      final messagePayload = json.encode({'message': text});
      _channel!.sink.add(messagePayload);
      if (kDebugMode) {
        print("WebSocket Sent: $messagePayload");
      }
    }
  }

  void disconnect() {
    _channel?.sink.close();
    _messageStreamController?.close();
    _channel = null;
    _messageStreamController = null;
    debugPrint("WebSocket: Disconnected.");
  }
}
