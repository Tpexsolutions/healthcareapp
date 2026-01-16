import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/app_text_styles.dart';
import 'package:tpex_healthcare/presentation/widgets/loading_indicator.dart';
import 'package:tpex_healthcare/services/chat_service.dart';
import 'package:tpex_healthcare/services/chat_socket_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

class ChatRoomScreen extends StatefulWidget {
  final Map<String, dynamic> conversation;

  const ChatRoomScreen({super.key, required this.conversation});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final ChatService _chatService = ChatService();
  final ChatSocketService _socketService = ChatSocketService();

  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];

  final Map<String, Future<Uint8List?>> _messagePhotoFutures = {};

  StreamSubscription<Map<String, dynamic>>? _sub;

  bool _loading = true;
  String? _error;

  String _role = '';
  String get _conversationId => (widget.conversation['id'] ?? '').toString();

  Map<String, dynamic> get _peer {
    final p = widget.conversation['peer'];
    return (p is Map) ? p.cast<String, dynamic>() : <String, dynamic>{};
  }

  Future<Uint8List?>? _peerAvatarFuture;

  @override
  void initState() {
    super.initState();
    final photoUrl = (_peer['photoUrl'] ?? '').toString();
    _peerAvatarFuture = _chatService.downloadPhotoBytes(photoUrl);
    _init();
  }

  Future<void> _init() async {
    try {
      final role = (await StorageService.getUserRole())?.trim() ?? '';
      _role = role;

      final id = _conversationId;
      if (id.trim().isEmpty) {
        throw Exception('Conversation not found');
      }

      final res = await _chatService.getMessages(conversationId: id, limit: 50);
      final raw = (res['messages'] as List?) ?? const [];
      _messages
        ..clear()
        ..addAll(raw.map((e) => (e as Map).cast<String, dynamic>()));

      await _socketService.joinConversation(id);
      _sub = _socketService.onMessageNew.listen(_handleSocketMessageNew);

      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _handleSocketMessageNew(Map<String, dynamic> data) {
    if (data['success'] != true) return;
    final msgRaw = data['message'];
    if (msgRaw is! Map) return;
    final msg = msgRaw.cast<String, dynamic>();

    if ((msg['conversationId'] ?? '').toString() != _conversationId) return;

    final clientMessageId = (data['clientMessageId'] ?? '').toString().trim();
    if (clientMessageId.isNotEmpty) {
      final idx = _messages.indexWhere((m) => (m['clientMessageId'] ?? '') == clientMessageId);
      if (idx >= 0) {
        setState(() {
          final merged = Map<String, dynamic>.from(msg);
          merged.remove('localBytes');
          _messages[idx] = merged;
        });
        return;
      }
    }

    setState(() {
      _messages.add(msg);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _socketService.leaveConversation(_conversationId);
    _controller.dispose();
    super.dispose();
  }

  bool _isMine(Map<String, dynamic> msg) {
    final senderRole = (msg['senderRole'] ?? '').toString();
    return senderRole == _role;
  }

  Future<Uint8List?> _getMessagePhotoBytes({required String messageId, required String photoUrl}) {
    final key = messageId.trim().isNotEmpty ? messageId.trim() : photoUrl.trim();
    if (key.isEmpty) return Future<Uint8List?>.value(null);
    return _messagePhotoFutures.putIfAbsent(key, () => _chatService.downloadPhotoBytes(photoUrl));
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final conversationId = _conversationId;
    final clientMessageId = DateTime.now().microsecondsSinceEpoch.toString();

    _controller.clear();

    final optimistic = <String, dynamic>{
      'id': '',
      'conversationId': conversationId,
      'senderRole': _role,
      'senderProfileId': '',
      'text': text,
      'createdAt': DateTime.now().toIso8601String(),
      'clientMessageId': clientMessageId,
    };

    setState(() {
      _messages.add(optimistic);
    });

    try {
      await _socketService.sendMessage(
        conversationId: conversationId,
        text: text,
        clientMessageId: clientMessageId,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
      try {
        final res = await _chatService.sendMessage(
          conversationId: conversationId,
          text: text,
          clientMessageId: clientMessageId,
        );
        final msgRaw = res['message'];
        if (msgRaw is Map) {
          final msg = msgRaw.cast<String, dynamic>();
          final idx = _messages.indexWhere((m) => (m['clientMessageId'] ?? '') == clientMessageId);
          if (idx >= 0) {
            setState(() {
              _messages[idx] = msg;
            });
          }
        }
      } catch (_) {}
    }
  }

  Future<void> _pickAndSendPhoto() async {
    final conversationId = _conversationId;
    if (conversationId.trim().isEmpty) return;

    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
      withData: true,
    );

    if (picked == null || picked.files.isEmpty) return;

    final file = picked.files.single;
    final bytes = file.bytes;
    final fileName = (file.name).trim();
    if (bytes == null || bytes.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to read selected image. Please try again.')),
      );
      return;
    }

    final caption = _controller.text.trim();
    _controller.clear();

    final clientMessageId = DateTime.now().microsecondsSinceEpoch.toString();
    final optimistic = <String, dynamic>{
      'id': '',
      'conversationId': conversationId,
      'senderRole': _role,
      'senderProfileId': '',
      'text': caption,
      'type': 'image',
      'photoUrl': '',
      'createdAt': DateTime.now().toIso8601String(),
      'clientMessageId': clientMessageId,
      'localBytes': Uint8List.fromList(bytes),
    };

    setState(() {
      _messages.add(optimistic);
    });

    try {
      final res = await _chatService.sendPhotoMessage(
        conversationId: conversationId,
        bytes: Uint8List.fromList(bytes),
        fileName: fileName.isNotEmpty ? fileName : 'photo.jpg',
        clientMessageId: clientMessageId,
        text: caption.isEmpty ? null : caption,
      );

      final msgRaw = res['message'];
      if (msgRaw is Map) {
        final msg = msgRaw.cast<String, dynamic>();
        final idx = _messages.indexWhere((m) => (m['clientMessageId'] ?? '') == clientMessageId);
        if (idx >= 0) {
          setState(() {
            _messages[idx] = msg;
          });
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final peerName = (_peer['fullName'] ?? '').toString();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            FutureBuilder<Uint8List?>(
              future: _peerAvatarFuture,
              builder: (context, snap) {
                final bytes = snap.data;
                if (bytes == null || bytes.isEmpty) {
                  return const CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.primarySoft,
                    child: Icon(Icons.person_outline, color: AppColors.primary, size: 18),
                  );
                }
                return CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.primarySoft,
                  backgroundImage: MemoryImage(bytes),
                );
              },
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(peerName.isNotEmpty ? peerName : 'Chat'),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: LoadingIndicator())
                : _error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            _error!,
                            style: AppTextStyles.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : _messages.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                'No messages yet.',
                                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _messages.length,
                            itemBuilder: (context, index) {
                              final msg = _messages[index];
                              final mine = _isMine(msg);
                              final type = (msg['type'] ?? 'text').toString();
                              final text = (msg['text'] ?? '').toString();
                              final photoUrl = (msg['photoUrl'] ?? '').toString();
                              final localBytes = msg['localBytes'];

                              final isImage = type == 'image';
                              final bubbleColor = isImage
                                  ? Colors.transparent
                                  : (mine ? AppColors.primary : Colors.grey[200]);
                              final textColor = isImage
                                  ? Colors.grey[900]
                                  : (mine ? Colors.white : Colors.grey[900]);

                              Widget bubbleChild;
                              if (type == 'image') {
                                final maxImageWidth = MediaQuery.of(context).size.width * 0.68;
                                bubbleChild = ConstrainedBox(
                                  constraints: BoxConstraints(maxWidth: maxImageWidth),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: localBytes is Uint8List
                                            ? Image.memory(
                                                localBytes,
                                                fit: BoxFit.scaleDown,
                                                filterQuality: FilterQuality.high,
                                              )
                                            : FutureBuilder<Uint8List?>(
                                                future: _getMessagePhotoBytes(
                                                  messageId: (msg['id'] ?? '').toString(),
                                                  photoUrl: photoUrl,
                                                ),
                                                builder: (context, snap) {
                                                  final bytes = snap.data;
                                                  if (bytes == null || bytes.isEmpty) {
                                                    return Container(
                                                      width: maxImageWidth,
                                                      height: 180,
                                                      color: Colors.black.withValues(alpha: 0.08),
                                                      alignment: Alignment.center,
                                                      child: const Icon(Icons.image_outlined, color: AppColors.textSecondary),
                                                    );
                                                  }
                                                  return Image.memory(
                                                    bytes,
                                                    fit: BoxFit.scaleDown,
                                                    filterQuality: FilterQuality.high,
                                                  );
                                                },
                                              ),
                                      ),
                                      if (text.trim().isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          text,
                                          style: TextStyle(color: textColor, fontSize: 14),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              } else {
                                bubbleChild = Text(
                                  text,
                                  style: TextStyle(color: textColor, fontSize: 14),
                                );
                              }

                              return Align(
                                alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(vertical: 4),
                                  padding: isImage
                                      ? EdgeInsets.zero
                                      : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: isImage
                                      ? null
                                      : BoxDecoration(
                                          color: bubbleColor,
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                  child: bubbleChild,
                                ),
                              );
                            },
                          ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: IconButton(
                      onPressed: _pickAndSendPhoto,
                      icon: const Icon(Icons.attach_file, color: AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      minLines: 1,
                      maxLines: 4,
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: IconButton(
                      icon: const Icon(Icons.send, size: 18, color: Colors.white),
                      onPressed: _send,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
