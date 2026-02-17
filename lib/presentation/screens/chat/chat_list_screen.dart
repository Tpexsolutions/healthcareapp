import 'dart:typed_data';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/app_text_styles.dart';
import 'package:tpex_healthcare/presentation/screens/chat/chat_screen.dart';
import 'package:tpex_healthcare/presentation/widgets/app_search_field.dart';
import 'package:tpex_healthcare/services/chat_service.dart';
import 'package:tpex_healthcare/services/chat_socket_service.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final ChatService _chatService = ChatService();
  final ChatSocketService _socket = ChatSocketService();
  StreamSubscription<Map<String, dynamic>>? _conversationUpdatedSub;
  StreamSubscription<Map<String, dynamic>>? _messageNewSub;
  late Future<List<Map<String, dynamic>>> _future;
  final TextEditingController _searchController = TextEditingController();
 
   final Map<String, Future<Uint8List?>> _avatarFutures = {};

  @override
  void initState() {
    super.initState();
    _future = _load();

    unawaited(
      _socket.connect().catchError((_) {}),
    );

    _conversationUpdatedSub = _socket.onConversationUpdated.listen((_) {
      if (!mounted) return;
      unawaited(_refresh());
    });

    _messageNewSub = _socket.onMessageNew.listen((_) {
      if (!mounted) return;
      unawaited(_refresh());
    });
  }

  @override
  void dispose() {
    _conversationUpdatedSub?.cancel();
    _messageNewSub?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final res = await _chatService.getMyConversations();
    final rows = (res['conversations'] as List?) ?? const [];
    return rows.map((e) => (e as Map).cast<String, dynamic>()).toList(growable: false);
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _load();
    });
    await _future;
  }
 
   Future<Uint8List?> _getAvatarBytes(String peerKey, String photoUrl) {
     final key = peerKey.trim().isEmpty ? photoUrl.trim() : peerKey.trim();
     if (key.isEmpty) return Future.value(null);
     return _avatarFutures.putIfAbsent(key, () => _chatService.downloadPhotoBytes(photoUrl));
   }
 
   String _formatLastActivity(String raw) {
     final s = raw.trim();
     if (s.isEmpty) return '';
     final dt = DateTime.tryParse(s);
     if (dt == null) return '';
     final local = dt.toLocal();
     return DateFormat('MMM d, y • h:mm a').format(local);
   }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: AppSearchField(
                controller: _searchController,
                hintText: 'Search chats…',
                onChanged: (_) => setState(() {}),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(snapshot.error.toString().replaceFirst('Exception: ', '')),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: _refresh,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final conversations = snapshot.data ?? const [];
                  if (conversations.isEmpty) {
                    return const Center(child: Text('No chats yet'));
                  }

                  final q = _searchController.text.trim().toLowerCase();
                  final filtered = q.isEmpty
                      ? conversations
                      : conversations.where((c) {
                          final peer = (c['peer'] as Map?)?.cast<String, dynamic>() ?? const {};
                          final name = (peer['fullName'] ?? '').toString().toLowerCase();
                          return name.contains(q);
                        }).toList(growable: false);

                  if (filtered.isEmpty) {
                    return const Center(child: Text('No chats found'));
                  }

                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final c = filtered[index];
                        final peer = (c['peer'] as Map?)?.cast<String, dynamic>() ?? const {};
                        final me = (c['me'] as Map?)?.cast<String, dynamic>() ?? const {};

                        final conversationId = (c['id'] ?? '').toString();
                        final peerRole = (peer['role'] ?? '').toString();
                        final peerId = (peer['id'] ?? '').toString();
                        final peerName = (peer['fullName'] ?? '').toString();
                        final peerPhotoUrl = (peer['photoUrl'] as String?);
                        final myRole = (me['role'] ?? '').toString();
                        final myProfileId = (me['id'] ?? '').toString();

                        final titleText = peerName.trim().isEmpty ? 'Chat' : peerName.trim();
                        final lastAtRaw = (c['lastMessageAt'] ?? '').toString();
                        final lastAtText = _formatLastActivity(lastAtRaw);

                        return Card(
                          elevation: 1,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ChatScreen(
                                    conversationId: conversationId,
                                    peerRole: peerRole,
                                    peerProfileId: peerId,
                                    peerName: peerName,
                                    peerPhotoUrl: peerPhotoUrl,
                                    myRole: myRole,
                                    myProfileId: myProfileId,
                                  ),
                                ),
                              );
                            },
                            leading: SizedBox(
                              width: 46,
                              height: 46,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  color: AppColors.primarySoft,
                                  child: (peerPhotoUrl == null || peerPhotoUrl.trim().isEmpty)
                                      ? const Icon(Icons.person_outline, color: AppColors.primary)
                                      : FutureBuilder<Uint8List?>(
                                          future: _getAvatarBytes(peerId, peerPhotoUrl),
                                          builder: (context, snap) {
                                            if (snap.connectionState != ConnectionState.done) {
                                              return const Icon(Icons.person_outline, color: AppColors.primary);
                                            }
                                            final bytes = snap.data;
                                            if (bytes == null || bytes.isEmpty) {
                                              return const Icon(Icons.person_outline, color: AppColors.primary);
                                            }
                                            return Image.memory(bytes, fit: BoxFit.cover);
                                          },
                                        ),
                                ),
                              ),
                            ),
                            title: Text(
                              titleText,
                              style: AppTextStyles.titleSmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: lastAtText.isEmpty
                                ? null
                                : Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      'Last activity: $lastAtText',
                                      style: AppTextStyles.bodySmall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                            trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
