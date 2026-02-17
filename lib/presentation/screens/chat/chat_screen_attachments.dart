part of 'chat_screen.dart';

extension _ChatScreenAttachments on _ChatScreenState {
  Future<Uint8List?> _getPeerAvatarBytes() {
    final url = (widget.peerPhotoUrl ?? '').trim();
    if (url.isEmpty) return Future.value(null);
    return _avatarFutures.putIfAbsent(url, () => _chatService.downloadPhotoBytes(url));
  }

  Future<void> _sendAttachment() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp', 'pdf'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final f = result.files.first;
      final bytes = f.bytes;
      if (bytes == null || bytes.isEmpty) return;

      final fileName = (f.name).trim().isEmpty ? 'file' : f.name.trim();
      final ext = fileName.toLowerCase();
      final mimeType = ext.endsWith('.pdf')
          ? 'application/pdf'
          : ext.endsWith('.png')
              ? 'image/png'
              : ext.endsWith('.webp')
                  ? 'image/webp'
                  : 'image/jpeg';
      final type = mimeType.startsWith('image/') ? 'image' : 'file';

      final clientMessageId = DateTime.now().microsecondsSinceEpoch.toString();

      final secretKey = await _fileCipher.newSecretKey();
      final keyBytes = await secretKey.extractBytes();
      final nonce = _fileCipher.newNonce();

      final secretBox = await _fileCipher.encrypt(
        bytes,
        secretKey: secretKey,
        nonce: nonce,
      );

      final meta = {
        'fileName': fileName,
        'mimeType': mimeType,
        'keyB64': base64Encode(keyBytes),
        'nonceB64': base64Encode(secretBox.nonce),
        'macB64': base64Encode(secretBox.mac.bytes),
      };

      setState(() {
        _messages.add(
          _ChatUiMessage(
            id: 'local:$clientMessageId',
            clientMessageId: clientMessageId,
            isMe: true,
            text: fileName,
            createdAt: DateTime.now(),
            type: type,
            mediaUrl: null,
            fileName: fileName,
            mimeType: mimeType,
            fileKeyB64: meta['keyB64'] as String,
            fileNonceB64: meta['nonceB64'] as String,
            fileMacB64: meta['macB64'] as String,
          ),
        );
      });
      await _persistLocalCache();

      final ciphertext = await _e2ee.encryptForPeer(
        peerRole: widget.peerRole,
        peerProfileId: widget.peerProfileId,
        plaintext: jsonEncode(meta),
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
            plaintext: jsonEncode(meta),
            forcePreKey: true,
          );
        }
      } catch (_) {
        senderCiphertext = null;
      }

      await _chatService.sendAttachmentMessage(
        conversationId: widget.conversationId,
        bytes: Uint8List.fromList(secretBox.cipherText),
        fileName: fileName,
        mimeType: mimeType,
        clientMessageId: clientMessageId,
        ciphertext: ciphertext,
        senderCiphertext: senderCiphertext,
      );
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

  Future<Uint8List?> _downloadEncryptedMedia(String url) {
    final key = url.trim();
    if (key.isEmpty) return Future.value(null);
    return _downloadFutures.putIfAbsent(key, () => _chatService.downloadBytes(url));
  }

  Future<Uint8List?> _decryptMediaBytes(_ChatUiMessage m) async {
    final url = (m.mediaUrl ?? '').trim();
    if (url.isEmpty) return null;
    if (m.fileKeyB64 == null || m.fileNonceB64 == null || m.fileMacB64 == null) return null;

    final encrypted = await _downloadEncryptedMedia(url);
    if (encrypted == null || encrypted.isEmpty) return null;

    final keyBytes = base64Decode(m.fileKeyB64!);
    final nonce = base64Decode(m.fileNonceB64!);
    final mac = Mac(base64Decode(m.fileMacB64!));
    final secretBox = SecretBox(encrypted, nonce: nonce, mac: mac);
    final plain = await _fileCipher.decrypt(secretBox, secretKey: SecretKey(keyBytes));
    return Uint8List.fromList(plain);
  }

  Future<void> _openAttachment(_ChatUiMessage m) async {
    final bytes = await _decryptMediaBytes(m);
    if (bytes == null || bytes.isEmpty) return;

    if (m.type == 'image') {
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (_) => Dialog(
          child: InteractiveViewer(
            child: Image.memory(bytes, fit: BoxFit.contain),
          ),
        ),
      );
      return;
    }

    final dir = await getTemporaryDirectory();
    final name = (m.fileName ?? 'file').trim().isEmpty ? 'file' : (m.fileName ?? 'file').trim();
    final path = '${dir.path}/$name';
    final file = File(path);
    await file.writeAsBytes(bytes, flush: true);
    await OpenFilex.open(file.path);
  }

  Widget _buildBubble(_ChatUiMessage m) {
    final align = m.isMe ? Alignment.centerRight : Alignment.centerLeft;
    final bg = m.isMe ? AppColors.primary : AppColors.surface;
    final border = m.isMe ? null : Border.all(color: AppColors.outline);
    final fg = m.isMe ? Colors.white : AppColors.textPrimary;
    final timeText = DateFormat('HH:mm').format(m.createdAt.toLocal());
    final timeColor = m.isMe ? Colors.white70 : AppColors.textSecondary;

    final isAttachment = m.type == 'image' || m.type == 'file';
    final canOpen = isAttachment && (m.mediaUrl ?? '').trim().isNotEmpty;

    return Align(
      alignment: align,
      child: InkWell(
        onTap: canOpen ? () => _openAttachment(m) : null,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
          decoration: BoxDecoration(
            color: bg,
            border: border,
            borderRadius: BorderRadius.circular(16),
            boxShadow: m.isMe
                ? null
                : const [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (isAttachment)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      m.type == 'image' ? Icons.image_outlined : Icons.picture_as_pdf_outlined,
                      color: fg,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        m.text,
                        style: AppTextStyles.bodyMedium.copyWith(color: fg),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              else
                Text(
                  m.text,
                  style: AppTextStyles.bodyMedium.copyWith(color: fg),
                ),
              const SizedBox(height: 4),
              Text(
                timeText,
                style: AppTextStyles.bodySmall.copyWith(color: timeColor, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
