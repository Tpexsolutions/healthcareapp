import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/app_text_styles.dart';
import 'package:tpex_healthcare/services/doctor_service.dart';
import 'package:tpex_healthcare/services/patient_service.dart';
import 'package:tpex_healthcare/services/chat_service.dart';
import 'package:tpex_healthcare/services/chat_socket_service.dart';
import 'package:tpex_healthcare/services/e2ee_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

part 'chat_screen_models.dart';
part 'chat_screen_attachments.dart';
part 'chat_screen_logic.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.peerRole,
    required this.peerProfileId,
    required this.peerName,
    this.peerPhotoUrl,
    this.myRole,
    this.myProfileId,
  });

  final String conversationId;
  final String peerRole;
  final String peerProfileId;
  final String peerName;
  final String? peerPhotoUrl;
  final String? myRole;
  final String? myProfileId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatService _chatService = ChatService();
  final ChatSocketService _socket = ChatSocketService();
  final E2eeService _e2ee = E2eeService();
  final DoctorService _doctorService = DoctorService();
  final PatientService _patientService = PatientService();

  final AesGcm _fileCipher = AesGcm.with256bits();

  final Map<String, Future<Uint8List?>> _downloadFutures = {};

  final Map<String, Future<Uint8List?>> _avatarFutures = {};

  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<_ChatUiMessage> _messages = <_ChatUiMessage>[];
  StreamSubscription<Map<String, dynamic>>? _sub;
  Timer? _pollTimer;
  String? _activeConversationId;
  bool _joinInProgress = false;
  bool _historyInProgress = false;
  DateTime? _lastHistoryFetchAt;

  static const String _chatCacheBoxName = 'chatCacheBox';
  Box? _chatCacheBox;

  bool _loading = true;
  String? _role;
  String? _myProfileId;

  bool _shouldSuppressSnackbar(String message) {
    final m = message.trim().toLowerCase();
    if (m.contains('chat connection timeout')) return true;
    if (m.contains('failed to connect to chat')) return true;
    return false;
  }

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _pollTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    // Best-effort leave (ignore errors in dispose).
    unawaited(_socket.leaveConversation(widget.conversationId));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showBlockingLoader = _loading && _messages.isEmpty;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        title: Row(
          children: [
            const SizedBox(width: 8),
            FutureBuilder<Uint8List?>(
              future: _getPeerAvatarBytes(),
              builder: (context, snap) {
                final bytes = snap.data;
                return CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.surfaceVariant,
                  backgroundImage: bytes == null || bytes.isEmpty ? null : MemoryImage(bytes),
                  child: bytes == null || bytes.isEmpty
                      ? const Icon(Icons.person_outline, color: AppColors.textSecondary)
                      : null,
                );
              },
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.peerName.trim().isEmpty ? 'Chat' : widget.peerName.trim(),
                style: AppTextStyles.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: showBlockingLoader
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    key: PageStorageKey<String>('chat:${widget.conversationId}'),
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final m = _messages[index];
                      return _buildBubble(m);
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: _sendAttachment,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(width: 42, height: 42),
                          icon: const Icon(Icons.attach_file, size: 22, color: AppColors.textSecondary),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _send(),
                            decoration: InputDecoration(
                              hintText: 'Type a message',
                              isDense: true,
                              filled: true,
                              fillColor: AppColors.surface,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: const BorderSide(color: AppColors.outlineVariant),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.shadow,
                                blurRadius: 12,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          child: IconButton(
                            onPressed: _send,
                            icon: const Icon(Icons.send, color: Colors.white),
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
