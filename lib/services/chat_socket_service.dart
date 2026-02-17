import 'dart:async';

import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:tpex_healthcare/core/constants/api_endpoints.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

class ChatSocketService {
  static final ChatSocketService _instance = ChatSocketService._internal();
  factory ChatSocketService() => _instance;
  ChatSocketService._internal();

  io.Socket? _socket;
  String? _connectedToken;

  final StreamController<Map<String, dynamic>> _messageController =
      StreamController<Map<String, dynamic>>.broadcast();

  final StreamController<Map<String, dynamic>> _conversationUpdatedController =
      StreamController<Map<String, dynamic>>.broadcast();

  final StreamController<Map<String, dynamic>> _appointmentChangedController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get onMessageNew => _messageController.stream;

  Stream<Map<String, dynamic>> get onConversationUpdated =>
      _conversationUpdatedController.stream;

  Stream<Map<String, dynamic>> get onAppointmentChanged =>
      _appointmentChangedController.stream;

  bool get isConnected => _socket?.connected == true;

  Future<void> connect() async {
    final token = await StorageService.getAuthToken();
    if (token == null || token.trim().isEmpty) {
      throw Exception('Unauthorized. Please login again.');
    }

    if (isConnected && _connectedToken == token) return;
    if (_socket != null && _connectedToken != token) {
      await disconnect();
    }

    final s = io.io(
      ApiEndpoints.baseUrl,
      io.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .setAuth({'token': token})
          .enableReconnection()
          .build(),
    );

    _socket = s;
    _connectedToken = token;

    s.on('connect', (_) {});
    s.on('disconnect', (_) {});

    s.on('message:new', (data) {
      if (data is Map) {
        _messageController.add(data.cast<String, dynamic>());
      }
    });

    s.on('conversation:updated', (data) {
      if (data is Map) {
        _conversationUpdatedController.add(data.cast<String, dynamic>());
      }
    });

    s.on('appointment:changed', (data) {
      if (data is Map) {
        _appointmentChangedController.add(data.cast<String, dynamic>());
      }
    });

    final completer = Completer<void>();
    Timer? timer;

    void finishOk() {
      timer?.cancel();
      if (!completer.isCompleted) completer.complete();
    }

    void finishErr(String message) {
      timer?.cancel();
      if (!completer.isCompleted) completer.completeError(Exception(message));
    }

    s.on('connect_error', (err) {
      final details = err == null ? '' : ' (${err.toString()})';
      finishErr('Failed to connect to chat$details');
    });

    timer = Timer(const Duration(seconds: 6), () {
      finishErr('Chat connection timeout');
    });

    if (s.connected == true) {
      finishOk();
    } else {
      s.once('connect', (_) => finishOk());
    }

    return completer.future;
  }

  Future<void> disconnect() async {
    _socket?.dispose();
    _socket = null;
    _connectedToken = null;
  }

  Future<void> joinConversation(String conversationId) async {
    await connect();
    final s = _socket;
    if (s == null) return;

    final completer = Completer<void>();
    s.emitWithAck('conversation:join', {'conversationId': conversationId}, ack: (data) {
      if (data is Map) {
        final m = data.cast<String, dynamic>();
        if (m['success'] == true) {
          completer.complete();
        } else {
          completer.completeError(Exception((m['message'] ?? 'Failed to join chat').toString()));
        }
      } else {
        completer.completeError(Exception('Failed to join chat'));
      }
    });

    return completer.future;
  }

  Future<void> leaveConversation(String conversationId) async {
    final s = _socket;
    if (s == null) return;

    final completer = Completer<void>();
    s.emitWithAck('conversation:leave', {'conversationId': conversationId}, ack: (data) {
      completer.complete();
    });

    return completer.future;
  }

  Future<Map<String, dynamic>> sendMessage({
    required String conversationId,
    required String ciphertext,
    required String clientMessageId,
    String? senderCiphertext,
  }) async {
    await connect();
    final s = _socket;
    if (s == null) {
      throw Exception('Chat is not connected');
    }

    final completer = Completer<Map<String, dynamic>>();
    s.emitWithAck(
      'message:send',
      {
        'conversationId': conversationId,
        'ciphertext': ciphertext,
        if (senderCiphertext != null && senderCiphertext.trim().isNotEmpty)
          'senderCiphertext': senderCiphertext.trim(),
        'clientMessageId': clientMessageId,
      },
      ack: (data) {
        if (data is Map) {
          final m = data.cast<String, dynamic>();
          if (m['success'] == true) {
            completer.complete(m);
          } else {
            completer.completeError(Exception((m['message'] ?? 'Failed to send message').toString()));
          }
        } else {
          completer.completeError(Exception('Failed to send message'));
        }
      },
    );

    return completer.future;
  }

  Future<void> ackMessage({
    required String conversationId,
    required String messageId,
  }) async {
    await connect();
    final s = _socket;
    if (s == null) return;

    final completer = Completer<void>();
    s.emitWithAck(
      'message:ack',
      {
        'conversationId': conversationId,
        'messageId': messageId,
      },
      ack: (_) {
        completer.complete();
      },
    );

    return completer.future;
  }
}
