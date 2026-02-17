part of 'chat_screen.dart';

class _ChatUiMessage {
  _ChatUiMessage({
    required this.id,
    required this.clientMessageId,
    required this.isMe,
    required this.text,
    required this.createdAt,
    required this.type,
    this.mediaUrl,
    this.fileName,
    this.mimeType,
    this.fileKeyB64,
    this.fileNonceB64,
    this.fileMacB64,
  });

  final String id;
  final String clientMessageId;
  final bool isMe;
  final String text;
  final DateTime createdAt;
  final String type;
  final String? mediaUrl;
  final String? fileName;
  final String? mimeType;
  final String? fileKeyB64;
  final String? fileNonceB64;
  final String? fileMacB64;
}
