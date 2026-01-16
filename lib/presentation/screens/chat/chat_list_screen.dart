import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/app_text_styles.dart';
import 'package:tpex_healthcare/presentation/screens/chat/chat_room_screen.dart';
import 'package:tpex_healthcare/presentation/widgets/app_search_field.dart';
import 'package:tpex_healthcare/presentation/widgets/loading_indicator.dart';
import 'package:tpex_healthcare/services/chat_service.dart';
import 'package:tpex_healthcare/services/chat_socket_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final ChatService _service = ChatService();
  final ChatSocketService _socketService = ChatSocketService();

  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  final Map<String, Future<Uint8List?>> _avatarFutures = {};

  Future<Uint8List?> _getAvatarBytes({required String peerId, required String photoUrl}) {
    final key = peerId.trim().isNotEmpty ? peerId.trim() : photoUrl.trim();
    if (key.isEmpty) {
      return Future<Uint8List?>.value(null);
    }
    return _avatarFutures.putIfAbsent(key, () => _service.downloadPhotoBytes(photoUrl));
  }

  List<Map<String, dynamic>> _conversations = const [];
  bool _loading = true;
  String? _error;
  String _role = '';

  List<Map<String, dynamic>> get _visibleConversations {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _conversations;

    return _conversations.where((c) {
      final peer = (c['peer'] as Map?)?.cast<String, dynamic>() ?? const {};
      final peerName = (peer['fullName'] ?? '').toString().toLowerCase();
      final last = (c['lastMessageText'] ?? '').toString().toLowerCase();
      return peerName.contains(q) || last.contains(q);
    }).toList(growable: false);
  }

  @override
  void initState() {
    super.initState();
    _init();
  }

  StreamSubscription<Map<String, dynamic>>? _sub;

  Future<List<Map<String, dynamic>>> _load() async {
    final role = (await StorageService.getUserRole())?.trim() ?? '';
    _role = role;

    final res = await _service.getMyConversations();
    final raw = (res['conversations'] as List?) ?? const [];
    return raw.map((e) => (e as Map).cast<String, dynamic>()).toList(growable: false);
  }

  Future<void> _init() async {
    try {
      final list = await _load();
      await _socketService.connect();
      _sub?.cancel();
      _sub = _socketService.onConversationUpdated.listen(_handleConversationUpdated);
      if (!mounted) return;
      setState(() {
        _conversations = list;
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

  void _handleConversationUpdated(Map<String, dynamic> data) {
    if (data['success'] != true) return;
    final convRaw = data['conversation'];
    if (convRaw is! Map) return;
    final update = convRaw.cast<String, dynamic>();
    final id = (update['id'] ?? '').toString();
    if (id.trim().isEmpty) return;

    final idx = _conversations.indexWhere((c) => (c['id'] ?? '').toString() == id);
    if (idx < 0) {
      _refresh();
      return;
    }

    final merged = Map<String, dynamic>.from(_conversations[idx]);
    if (update.containsKey('lastMessageText')) {
      merged['lastMessageText'] = update['lastMessageText'];
    }
    if (update.containsKey('lastMessageAt')) {
      merged['lastMessageAt'] = update['lastMessageAt'];
    }

    final next = List<Map<String, dynamic>>.from(_conversations);
    next.removeAt(idx);
    next.insert(0, merged);

    if (!mounted) return;
    setState(() {
      _conversations = next;
    });
  }

  Future<void> _refresh() async {
    try {
      final list = await _load();
      if (!mounted) return;
      setState(() {
        _conversations = list;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visibleConversations;

    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: LoadingIndicator())
            : (_role != 'doctor' && _role != 'patient')
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Chat is available for doctors and patients only.',
                        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : _error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodyMedium,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _init,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _conversations.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.chat_bubble_outline,
                                      size: 64, color: AppColors.textTertiary),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No Chats Yet',
                                    style: AppTextStyles.titleMedium
                                        .copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Your conversations will appear here.',
                                    style: AppTextStyles.bodyMedium
                                        .copyWith(color: AppColors.textSecondary),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          )
                        : Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                                child: AppSearchField(
                                  controller: _searchController,
                                  hintText: 'Search',
                                  onChanged: (v) {
                                    setState(() {
                                      _query = v;
                                    });
                                  },
                                ),
                              ),
                              Expanded(
                                child: visible.isEmpty
                                    ? Center(
                                        child: Padding(
                                          padding: const EdgeInsets.all(24),
                                          child: Text(
                                            'No results found',
                                            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      )
                                    : RefreshIndicator(
                                        onRefresh: _refresh,
                                        child: ListView.separated(
                                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                                          itemCount: visible.length,
                                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                                          itemBuilder: (context, index) {
                                            final c = visible[index];
                                            final peer = (c['peer'] as Map?)?.cast<String, dynamic>() ?? const {};
                                            final peerName = (peer['fullName'] as String?) ?? '';
                                            final last = (c['lastMessageText'] as String?) ?? '';

                                            final peerId = (peer['id'] ?? '').toString();
                                            final photoUrl = (peer['photoUrl'] ?? '').toString();

                                            return Card(
                                              elevation: 1,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                              clipBehavior: Clip.antiAlias,
                                              child: ListTile(
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                                leading: SizedBox(
                                                  width: 44,
                                                  height: 44,
                                                  child: FutureBuilder<Uint8List?>(
                                                    future: _getAvatarBytes(peerId: peerId, photoUrl: photoUrl),
                                                    builder: (context, snap) {
                                                      final bytes = snap.data;
                                                      if (bytes == null || bytes.isEmpty) {
                                                        return const CircleAvatar(
                                                          backgroundColor: AppColors.primarySoft,
                                                          child: Icon(Icons.person_outline, color: AppColors.primary),
                                                        );
                                                      }
                                                      return CircleAvatar(
                                                        backgroundColor: AppColors.primarySoft,
                                                        backgroundImage: MemoryImage(bytes),
                                                      );
                                                    },
                                                  ),
                                                ),
                                                title: Text(
                                                  peerName.isNotEmpty ? peerName : 'Chat',
                                                  style: AppTextStyles.titleSmall,
                                                ),
                                                subtitle: Text(
                                                  last.isNotEmpty ? last : 'Tap to open chat',
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: AppTextStyles.bodySmall,
                                                ),
                                                onTap: () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) => ChatRoomScreen(conversation: c),
                                                    ),
                                                  );
                                                },
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                              ),
                            ],
                          ),
      ),
    );
  }
}
