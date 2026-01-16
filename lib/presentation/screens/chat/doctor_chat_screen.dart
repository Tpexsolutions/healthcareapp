// doctor_chat_screen.dart
// - Simple in-app chat UI between user and doctor (local only, no backend)

import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';

/// DoctorChatScreen.
class DoctorChatScreen extends StatefulWidget {
  final DoctorEntity doctor;

  /// DoctorChatScreen.
  const DoctorChatScreen({super.key, required this.doctor});

  @override
  /// createState.
  State<DoctorChatScreen> createState() => _DoctorChatScreenState();
}

/// _DoctorChatScreenState.
class _DoctorChatScreenState extends State<DoctorChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  // In-memory chat history for this screen only.
  // This is not persisted and is cleared if the screen is closed.
  final List<_ChatMessage> _messages = [];

  @override
  /// dispose.
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  /// _sendMessage.
  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(
        _ChatMessage(
          text: text,
          isUser: true,
          timestamp: DateTime.now(),
        ),
      );
      // Simple auto-reply to simulate doctor side.
      // This keeps the demo chat feeling interactive without a backend.
      _messages.add(
        _ChatMessage(
          text:
              'Thanks for your message. This is a demo chat — the doctor will respond here.',
          isUser: false,
          timestamp: DateTime.now(),
        ),
      );
    });

    _messageController.clear();
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Scaffold.
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Start a conversation with ${widget.doctor.name} about your health concerns.',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      /// Align.
                      return Align(
                        alignment: msg.isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: msg.isUser
                                ? AppColors.primary
                                : Colors.grey[200],
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            msg.text,
                            style: TextStyle(
                              color:
                                  msg.isUser ? Colors.white : Colors.grey[900],
                              fontSize: 14,
                            ),
                          ),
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
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                      minLines: 1,
                      maxLines: 4,
                    ),
                  ),
                  /// SizedBox.
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: IconButton(
                      icon: const Icon(
                        Icons.send,
                        size: 18,
                        color: Colors.white,
                      ),
                      onPressed: _sendMessage,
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

/// _ChatMessage.
class _ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  _ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}


