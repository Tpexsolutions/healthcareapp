part of 'chat_screen.dart';

extension _ChatScreenLogic on _ChatScreenState {
  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      final id = (_activeConversationId ?? '').trim();
      if (id.isNotEmpty) {
        try {
          await _tryJoinConversationSilently(id);
          _stopPolling();
        } catch (_) {}
      }
      try {
        final now = DateTime.now();
        final last = _lastHistoryFetchAt;
        if (last == null || now.difference(last) >= const Duration(seconds: 15)) {
          _lastHistoryFetchAt = now;
          await _loadHistory();
        }
      } catch (_) {}
    });
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<void> _init() async {
    final conversationId = widget.conversationId.trim();
    try {
      if (conversationId.isEmpty) {
        throw Exception('Valid conversation id is required');
      }

      _activeConversationId = conversationId;

      final passedRole = (widget.myRole ?? '').trim().toLowerCase();
      final passedId = (widget.myProfileId ?? '').trim();
      if (passedRole.isNotEmpty) _role = passedRole;
      if (passedId.isNotEmpty) _myProfileId = passedId;

      _chatCacheBox = await Hive.openBox(_ChatScreenState._chatCacheBoxName);
      await _loadLocalCache();

      if (mounted) {
        setState(() {
          _loading = false;
        });
      }

      unawaited(_bootstrapRealtimeAndHistory(conversationId));
    } catch (e) {
      if (mounted) {
        final msg = e.toString().replaceFirst('Exception: ', '');
        if (!_shouldSuppressSnackbar(msg)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg)),
          );
        }
      }
      if (mounted) {
        setState(() {
          // If we already have cached messages on screen, keep UI stable and
          // don't show a blocking loader just because init failed.
          _loading = false;
        });
      }
    }
  }

  Future<void> _bootstrapRealtimeAndHistory(String conversationId) async {
    try {
      await _e2ee.ensureInitialized();
      try {
        await _e2ee.publishMyBundle();
      } catch (_) {}

      // If myRole/myProfileId were passed in (from conversations list), avoid slow probing.
      if (((_role ?? '').trim().isEmpty) || ((_myProfileId ?? '').trim().isEmpty)) {
        final storedRoleRaw = (await StorageService.getUserRole())?.trim();
        final storedRole = storedRoleRaw?.toLowerCase();
        _role ??= storedRole;

        // Don't trust stored role alone (it can be stale between logins).
        // Instead, infer current role by probing profile endpoints.
        try {
          final res = await _doctorService.getMyDoctorProfile();
          final out = (res['doctor'] as Map?)?.cast<String, dynamic>();
          final id = (out?['id'] ?? '').toString().trim();
          if (id.isNotEmpty) {
            _role = 'doctor';
            _myProfileId = id;
          }
        } catch (_) {
          // Ignore.
        }

        if ((_myProfileId ?? '').trim().isEmpty) {
          try {
            final res = await _patientService.getMyPatientProfile();
            final out = (res['patient'] as Map?)?.cast<String, dynamic>();
            final id = (out?['id'] ?? '').toString().trim();
            if (id.isNotEmpty) {
              _role = 'patient';
              _myProfileId = id;
            }
          } catch (_) {
            // Ignore.
          }
        }
      }

      await _tryJoinConversationSilently(conversationId);

      _sub ??= _socket.onMessageNew.listen((event) async {
        final msg = (event['message'] as Map?)?.cast<String, dynamic>();
        if (msg == null) return;
        if ((msg['conversationId'] ?? '').toString() != conversationId) return;

        final senderRole = (msg['senderRole'] ?? '').toString().trim().toLowerCase();
        final senderProfileId = (msg['senderProfileId'] ?? '').toString().trim();
        final messageId = (msg['id'] ?? '').toString().trim();
        final clientMessageId = (msg['clientMessageId'] ?? '').toString().trim();
        final type = (msg['type'] ?? 'text').toString().trim();
        final ciphertext = (msg['ciphertext'] ?? '').toString();
        final senderCiphertext = (msg['senderCiphertext'] ?? '').toString();
        final createdAt = DateTime.tryParse((msg['createdAt'] ?? '').toString()) ?? DateTime.now();
        final mediaUrl = (msg['mediaUrl'] as String?)?.trim();
        final media = (msg['media'] as Map?)?.cast<String, dynamic>();

        if (clientMessageId.isNotEmpty) {
          final updated = _reconcileOptimisticWithServerEcho(
            clientMessageId: clientMessageId,
            serverMessageId: messageId,
            createdAt: createdAt,
            mediaUrl: mediaUrl,
          );
          if (updated) {
            await _persistLocalCache();
            if (!mounted) return;
            setState(() {});
            return;
          }
        }

        final myId = (_myProfileId ?? '').trim();
        final isMe = myId.isNotEmpty && senderProfileId == myId;
        String text = '';
        Map<String, dynamic> meta = const {};

        if (type == 'text') {
          try {
            final cipherToDecrypt = isMe && senderCiphertext.trim().isNotEmpty ? senderCiphertext : ciphertext;
            text = await _e2ee.decryptFromPeer(
              peerRole: senderRole,
              peerProfileId: senderProfileId,
              ciphertextB64: cipherToDecrypt,
            );
          } catch (_) {
            debugPrint(
              'E2EE decrypt failed (socket text) messageId=$messageId senderRole=$senderRole senderProfileId=$senderProfileId isMe=$isMe',
            );
            text = isMe
                ? (_findLocalPlaintextByClientMessageId(clientMessageId) ?? '[sent]')
                : '[encrypted]';
          }
          if (!isMe) {
            try {
              await _socket.ackMessage(conversationId: conversationId, messageId: messageId);
            } catch (_) {
              // Ignore ack failures.
            }
          }
        } else {
          try {
            final cipherToDecrypt = isMe && senderCiphertext.trim().isNotEmpty ? senderCiphertext : ciphertext;
            final metaJson = await _e2ee.decryptFromPeer(
              peerRole: senderRole,
              peerProfileId: senderProfileId,
              ciphertextB64: cipherToDecrypt,
            );
            meta = (jsonDecode(metaJson) as Map).cast<String, dynamic>();
          } catch (_) {
            debugPrint(
              'E2EE decrypt failed (attachment meta) messageId=$messageId senderRole=$senderRole senderProfileId=$senderProfileId isMe=$isMe',
            );
            meta = const {};
          }
          if (isMe) {
            text = (meta['fileName'] as String?)?.trim().isNotEmpty == true
                ? (meta['fileName'] as String)
                : (_findLocalPlaintextByClientMessageId(clientMessageId) ?? (media?['filename']?.toString() ?? '[file]'));
          } else {
            text = (meta['fileName'] ?? media?['filename'] ?? (type == 'image' ? 'Photo' : 'File')).toString();
            try {
              await _socket.ackMessage(conversationId: conversationId, messageId: messageId);
            } catch (_) {
              // Ignore ack failures.
            }
          }
        }

        if (!mounted) return;
        if (isMe && clientMessageId.isNotEmpty) {
          final updated = _reconcileOptimisticWithServerEcho(
            clientMessageId: clientMessageId,
            serverMessageId: messageId,
            createdAt: createdAt,
            mediaUrl: mediaUrl,
          );
          if (updated) {
            await _persistLocalCache();
            if (!mounted) return;
            setState(() {});
            return;
          }
        }

        final inserted = _upsertByServerId(
          serverMessageId: messageId,
          clientMessageId: clientMessageId,
          isMe: isMe,
          text: text,
          createdAt: createdAt,
          type: type,
          mediaUrl: mediaUrl,
          fileName: (meta['fileName'] as String?) ?? (media?['filename'] as String?),
          mimeType: (meta['mimeType'] as String?) ?? (media?['contentType'] as String?),
          fileKeyB64: (meta['keyB64'] as String?),
          fileNonceB64: (meta['nonceB64'] as String?),
          fileMacB64: (meta['macB64'] as String?),
        );
        if (inserted) {
          await _persistLocalCache();
          if (!mounted) return;
          setState(() {});
        }
      });

      try {
        await _loadHistory();
      } catch (_) {}
    } catch (_) {}
  }

  Future<void> _tryJoinConversationSilently(String conversationId) async {
    if (_joinInProgress) return;
    _joinInProgress = true;
    try {
      await _socket.joinConversation(conversationId).timeout(const Duration(seconds: 4));
      _stopPolling();
    } catch (_) {
      _startPolling();
    } finally {
      _joinInProgress = false;
    }
  }

  String? _findLocalPlaintextByClientMessageId(String clientMessageId) {
    final id = clientMessageId.trim();
    if (id.isEmpty) return null;
    for (final m in _messages.reversed) {
      if (m.clientMessageId == id) return m.text;
    }
    return null;
  }

  String _cacheKeyV1() => 'conversation:${widget.conversationId}';

  String _cacheKeyV2() {
    final id = (_myProfileId ?? '').trim();
    final role = (_role ?? '').trim();
    final suffix = id.isNotEmpty ? id : (role.isNotEmpty ? role : 'unknown');
    return 'conversation:${widget.conversationId}:$suffix';
  }

  Future<void> _loadLocalCache() async {
    final box = _chatCacheBox;
    if (box == null) return;

    final conversationId = widget.conversationId;
    final profileId = (_myProfileId ?? '').trim();
    final role = (_role ?? '').trim();
    String? userId;
    try {
      userId = (await StorageService.getUserId())?.trim();
    } catch (_) {
      userId = null;
    }

    final keys = <String>[];
    if (profileId.isNotEmpty) keys.add('conversation:$conversationId:$profileId');
    if (userId != null && userId.isNotEmpty) keys.add('conversation:$conversationId:$userId');
    if (role.isNotEmpty) keys.add('conversation:$conversationId:$role');
    keys.add(_cacheKeyV2());
    keys.add(_cacheKeyV1());

    List<dynamic>? raw;
    for (final k in keys) {
      final v = box.get(k);
      if (v is List && v.isNotEmpty) {
        raw = v;
        break;
      }
    }

    if (raw == null || raw.isEmpty) return;

    final loaded = <_ChatUiMessage>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final m = item.cast<String, dynamic>();

      final id = (m['id'] ?? '').toString();
      final clientMessageId = (m['clientMessageId'] ?? '').toString();
      final isMe = m['isMe'] == true;
      final text = (m['text'] ?? '').toString();
      final createdAt = DateTime.tryParse((m['createdAt'] ?? '').toString()) ?? DateTime.now();
      final type = (m['type'] ?? 'text').toString();
      final mediaUrl = (m['mediaUrl'] as String?)?.toString();
      final fileName = (m['fileName'] as String?)?.toString();
      final mimeType = (m['mimeType'] as String?)?.toString();
      final keyB64 = (m['fileKeyB64'] as String?)?.toString();
      final nonceB64 = (m['fileNonceB64'] as String?)?.toString();
      final macB64 = (m['fileMacB64'] as String?)?.toString();

      if (id.trim().isEmpty) continue;
      loaded.add(
        _ChatUiMessage(
          id: id,
          clientMessageId: clientMessageId,
          isMe: isMe,
          text: text,
          createdAt: createdAt,
          type: type,
          mediaUrl: mediaUrl,
          fileName: fileName,
          mimeType: mimeType,
          fileKeyB64: keyB64,
          fileNonceB64: nonceB64,
          fileMacB64: macB64,
        ),
      );
    }

    loaded.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    _messages
      ..clear()
      ..addAll(loaded);

    if (mounted) setState(() {});
  }

  Future<void> _persistLocalCache() async {
    final box = _chatCacheBox;
    if (box == null) return;

    final max = 200;
    final slice = _messages.length <= max ? _messages : _messages.sublist(_messages.length - max);

    final conversationId = widget.conversationId;
    final profileId = (_myProfileId ?? '').trim();
    final role = (_role ?? '').trim();
    String? userId;
    try {
      userId = (await StorageService.getUserId())?.trim();
    } catch (_) {
      userId = null;
    }

    final keys = <String>{};
    if (profileId.isNotEmpty) keys.add('conversation:$conversationId:$profileId');
    if (userId != null && userId.isNotEmpty) keys.add('conversation:$conversationId:$userId');
    if (keys.isEmpty && role.isNotEmpty) keys.add('conversation:$conversationId:$role');
    if (keys.isEmpty) keys.add(_cacheKeyV2());

    final payload = slice
        .map(
          (m) => {
            'id': m.id,
            'clientMessageId': m.clientMessageId,
            'isMe': m.isMe,
            'text': m.text,
            'createdAt': m.createdAt.toIso8601String(),
            'type': m.type,
            'mediaUrl': m.mediaUrl,
            'fileName': m.fileName,
            'mimeType': m.mimeType,
            'fileKeyB64': m.fileKeyB64,
            'fileNonceB64': m.fileNonceB64,
            'fileMacB64': m.fileMacB64,
          },
        )
        .toList(growable: false);

    for (final k in keys) {
      await box.put(k, payload);
    }
  }

  bool _reconcileOptimisticWithServerEcho({
    required String clientMessageId,
    required String serverMessageId,
    required DateTime createdAt,
    String? mediaUrl,
  }) {
    final idx = _messages.indexWhere((m) => m.clientMessageId == clientMessageId);
    if (idx < 0) return false;

    final existing = _messages[idx];
    _messages[idx] = _ChatUiMessage(
      id: serverMessageId,
      clientMessageId: clientMessageId,
      isMe: existing.isMe,
      text: existing.text,
      createdAt: createdAt,
      type: existing.type,
      mediaUrl: mediaUrl ?? existing.mediaUrl,
      fileName: existing.fileName,
      mimeType: existing.mimeType,
      fileKeyB64: existing.fileKeyB64,
      fileNonceB64: existing.fileNonceB64,
      fileMacB64: existing.fileMacB64,
    );
    return true;
  }

  bool _upsertByServerId({
    required String serverMessageId,
    required String clientMessageId,
    required bool isMe,
    required String text,
    required DateTime createdAt,
    required String type,
    String? mediaUrl,
    String? fileName,
    String? mimeType,
    String? fileKeyB64,
    String? fileNonceB64,
    String? fileMacB64,
  }) {
    if (serverMessageId.trim().isEmpty) return false;

    final existingIdx = _messages.indexWhere((m) => m.id == serverMessageId);
    if (existingIdx >= 0) {
      final existing = _messages[existingIdx];
      final shouldReplaceText = (existing.text.trim().isEmpty || existing.text == '[encrypted]') &&
          text.trim().isNotEmpty &&
          text != '[encrypted]';
      if (existing.isMe != isMe || existing.type != type || existing.mediaUrl != mediaUrl || shouldReplaceText) {
        _messages[existingIdx] = _ChatUiMessage(
          id: serverMessageId,
          clientMessageId: existing.clientMessageId.isNotEmpty ? existing.clientMessageId : clientMessageId,
          isMe: isMe,
          text: shouldReplaceText ? text : existing.text,
          createdAt: createdAt,
          type: type,
          mediaUrl: mediaUrl,
          fileName: fileName,
          mimeType: mimeType,
          fileKeyB64: fileKeyB64,
          fileNonceB64: fileNonceB64,
          fileMacB64: fileMacB64,
        );
        _messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        return true;
      }
      return false;
    }

    _messages.add(
      _ChatUiMessage(
        id: serverMessageId,
        clientMessageId: clientMessageId,
        isMe: isMe,
        text: text,
        createdAt: createdAt,
        type: type,
        mediaUrl: mediaUrl,
        fileName: fileName,
        mimeType: mimeType,
        fileKeyB64: fileKeyB64,
        fileNonceB64: fileNonceB64,
        fileMacB64: fileMacB64,
      ),
    );
    _messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return true;
  }

  Future<void> _loadHistory() async {
    if (_historyInProgress) return;
    _historyInProgress = true;
    try {
      final res = await _chatService.getMessages(conversationId: widget.conversationId, limit: 50);
      final rows = (res['messages'] as List?) ?? const [];

      final myId = (_myProfileId ?? '').trim();

      for (final r in rows) {
        final m = (r as Map).cast<String, dynamic>();
        final senderRole = (m['senderRole'] ?? '').toString().trim().toLowerCase();
        final senderProfileId = (m['senderProfileId'] ?? '').toString().trim();
        final messageId = (m['id'] ?? '').toString().trim();
        final clientMessageId = (m['clientMessageId'] ?? '').toString().trim();
        final ciphertext = (m['ciphertext'] ?? '').toString();
        final senderCiphertext = (m['senderCiphertext'] ?? '').toString();
        final type = (m['type'] ?? 'text').toString().trim();
        final mediaUrl = (m['mediaUrl'] as String?)?.trim();
        final media = (m['media'] as Map?)?.cast<String, dynamic>();

        final isMe = myId.isNotEmpty && senderProfileId == myId;
        String text = '';
        Map<String, dynamic> meta = const {};

        if (type == 'text') {
          try {
            final cipherToDecrypt = isMe && senderCiphertext.trim().isNotEmpty ? senderCiphertext : ciphertext;
            text = await _e2ee.decryptFromPeer(
              peerRole: senderRole,
              peerProfileId: senderProfileId,
              ciphertextB64: cipherToDecrypt,
            );
          } catch (_) {
            debugPrint(
              'E2EE decrypt failed (text) messageId=$messageId senderRole=$senderRole senderProfileId=$senderProfileId isMe=$isMe',
            );
            text = isMe
                ? (_findLocalPlaintextByClientMessageId(clientMessageId) ?? '[sent]')
                : '[encrypted]';
          }
          if (!isMe) {
            try {
              await _chatService.ackMessage(conversationId: widget.conversationId, messageId: messageId);
            } catch (_) {}
          }
        } else {
          try {
            final cipherToDecrypt = isMe && senderCiphertext.trim().isNotEmpty ? senderCiphertext : ciphertext;
            final metaJson = await _e2ee.decryptFromPeer(
              peerRole: senderRole,
              peerProfileId: senderProfileId,
              ciphertextB64: cipherToDecrypt,
            );
            meta = (jsonDecode(metaJson) as Map).cast<String, dynamic>();
          } catch (_) {
            debugPrint(
              'E2EE decrypt failed (history attachment meta) messageId=$messageId senderRole=$senderRole senderProfileId=$senderProfileId isMe=$isMe',
            );
            meta = const {};
          }

          if (isMe) {
            text = (meta['fileName'] as String?)?.trim().isNotEmpty == true
                ? (meta['fileName'] as String)
                : (_findLocalPlaintextByClientMessageId(clientMessageId) ?? (media?['filename']?.toString() ?? '[file]'));
          } else {
            text = (meta['fileName'] ?? media?['filename'] ?? (type == 'image' ? 'Photo' : 'File')).toString();
            try {
              await _chatService.ackMessage(conversationId: widget.conversationId, messageId: messageId);
            } catch (_) {
              // Ignore ack failures so history rendering never breaks.
            }
          }
        }

        final createdAt = DateTime.tryParse((m['createdAt'] ?? '').toString()) ?? DateTime.now();

        if (clientMessageId.isNotEmpty) {
          final updated = _reconcileOptimisticWithServerEcho(
            clientMessageId: clientMessageId,
            serverMessageId: messageId,
            createdAt: createdAt,
            mediaUrl: mediaUrl,
          );
          if (updated) {
            continue;
          }
        }

        _upsertByServerId(
          serverMessageId: messageId,
          clientMessageId: clientMessageId,
          isMe: isMe,
          text: text,
          createdAt: createdAt,
          type: type,
          mediaUrl: mediaUrl,
          fileName: (meta['fileName'] as String?) ?? (media?['filename'] as String?),
          mimeType: (meta['mimeType'] as String?) ?? (media?['contentType'] as String?),
          fileKeyB64: (meta['keyB64'] as String?),
          fileNonceB64: (meta['nonceB64'] as String?),
          fileMacB64: (meta['macB64'] as String?),
        );
      }

      await _persistLocalCache();

      if (mounted) {
        setState(() {});
      }
    } finally {
      _historyInProgress = false;
    }
  }

  Future<void> _send() async {
    final plain = _messageController.text.trim();
    if (plain.isEmpty) return;

    final clientMessageId = DateTime.now().microsecondsSinceEpoch.toString();

    setState(() {
      _messages.add(
        _ChatUiMessage(
          id: 'local:$clientMessageId',
          clientMessageId: clientMessageId,
          isMe: true,
          text: plain,
          createdAt: DateTime.now(),
          type: 'text',
        ),
      );
      _messageController.clear();
    });

    await _persistLocalCache();

    try {
      final ciphertext = await _e2ee.encryptForPeer(
        peerRole: widget.peerRole,
        peerProfileId: widget.peerProfileId,
        plaintext: plain,
        forcePreKey: true,
      );

      String? senderCiphertext;
      try {
        final role = (_role ?? '').trim();
        final myId = (_myProfileId ?? '').trim();
        if (role.isNotEmpty && myId.isNotEmpty) {
          senderCiphertext = await _e2ee.encryptForPeer(
            peerRole: role,
            peerProfileId: myId,
            plaintext: plain,
            forcePreKey: true,
          );
        }
      } catch (_) {
        senderCiphertext = null;
      }

      Map<String, dynamic>? result;
      try {
        result = await _socket.sendMessage(
          conversationId: widget.conversationId,
          ciphertext: ciphertext,
          clientMessageId: clientMessageId,
          senderCiphertext: senderCiphertext,
        );
      } catch (_) {
        result = await _chatService.sendMessage(
          conversationId: widget.conversationId,
          ciphertext: ciphertext,
          clientMessageId: clientMessageId,
          senderCiphertext: senderCiphertext,
        );
      }

      final msg = (result['message'] as Map?)?.cast<String, dynamic>();
      if (msg != null) {
        final messageId = (msg['id'] ?? '').toString().trim();
        final createdAt = DateTime.tryParse((msg['createdAt'] ?? '').toString()) ?? DateTime.now();
        if (messageId.isNotEmpty) {
          _reconcileOptimisticWithServerEcho(
            clientMessageId: clientMessageId,
            serverMessageId: messageId,
            createdAt: createdAt,
            mediaUrl: (msg['mediaUrl'] as String?)?.trim(),
          );
          await _persistLocalCache();
          if (mounted) setState(() {});
        }
      }
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (!_shouldSuppressSnackbar(msg)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg)),
        );
      }
    }
  }
}
