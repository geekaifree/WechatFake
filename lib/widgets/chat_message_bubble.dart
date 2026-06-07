import 'dart:io';
import 'package:flutter/material.dart';
import '../models/fake_message.dart';
import '../theme/wechat_theme.dart';

class ChatMessageBubble extends StatelessWidget {
  final FakeMessage message;
  final String senderAvatar;
  final int senderAvatarColor;
  final String? senderImagePath;
  final bool showAvatar;

  const ChatMessageBubble({
    super.key,
    required this.message,
    this.senderAvatar = '😊',
    this.senderAvatarColor = 0,
    this.senderImagePath,
    this.showAvatar = true,
  });

  static const List<Color> avatarColors = [
    Color(0xFF7CB3F0),
    Color(0xFFF07C7C),
    Color(0xFF7CF0A8),
    Color(0xFFF0D87C),
    Color(0xFFB47CF0),
    Color(0xFFF07CB4),
    Color(0xFF7CE8F0),
    Color(0xFFF0A87C),
  ];

  @override
  Widget build(BuildContext context) {
    if (message.type == FakeMessageType.system) {
      return _buildSystemMessage();
    }

    final isSelf = message.isSelf;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment:
            isSelf ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isSelf) ...[
            showAvatar
                ? _buildAvatar()
                : const SizedBox(width: 32),
            const SizedBox(width: 8),
          ],
          Flexible(child: _buildBubble(isSelf)),
          if (isSelf) ...[
            const SizedBox(width: 8),
            showAvatar
                ? _buildAvatar()
                : const SizedBox(width: 32),
          ],
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    final color = avatarColors[senderAvatarColor % avatarColors.length];
    final hasImage = senderImagePath != null &&
        senderImagePath!.isNotEmpty &&
        File(senderImagePath!).existsSync();

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: hasImage ? null : color,
        borderRadius: BorderRadius.circular(4),
        image: hasImage
            ? DecorationImage(
                image: FileImage(File(senderImagePath!)),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: hasImage
          ? null
          : Center(
              child: Text(
                senderAvatar,
                style: const TextStyle(fontSize: 18),
              ),
            ),
    );
  }

  Widget _buildBubble(bool isSelf) {
    switch (message.type) {
      case FakeMessageType.text:
        return _buildTextBubble(isSelf);
      case FakeMessageType.image:
        return _buildImageBubble(isSelf);
      case FakeMessageType.voice:
        return _buildVoiceBubble(isSelf);
      case FakeMessageType.redPacket:
        return _buildRedPacketBubble(isSelf);
      case FakeMessageType.transfer:
        return _buildTransferBubble(isSelf);
      case FakeMessageType.system:
        return _buildSystemMessage();
    }
  }

  Widget _buildTextBubble(bool isSelf) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isSelf ? WeChatTheme.bubbleSelf : WeChatTheme.bubbleOther,
        borderRadius: BorderRadius.circular(WeChatTheme.bubbleRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Text(
        message.content,
        style: const TextStyle(
          fontSize: 14,
          color: WeChatTheme.bubbleText,
          height: 1.4,
        ),
      ),
    );
  }

  Widget _buildImageBubble(bool isSelf) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 160, maxHeight: 200),
      decoration: BoxDecoration(
        color: isSelf ? WeChatTheme.bubbleSelf : WeChatTheme.bubbleOther,
        borderRadius: BorderRadius.circular(WeChatTheme.bubbleRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(WeChatTheme.bubbleRadius),
        child: Container(
          width: 140,
          height: 120,
          color: const Color(0xFFE8E8E8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.image, size: 40, color: WeChatTheme.textTertiary),
              if (message.imageDesc != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    message.imageDesc!,
                    style: const TextStyle(fontSize: 11, color: WeChatTheme.textSecondary),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVoiceBubble(bool isSelf) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isSelf ? WeChatTheme.bubbleSelf : WeChatTheme.bubbleOther,
        borderRadius: BorderRadius.circular(WeChatTheme.bubbleRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isSelf) ...[
            const Icon(Icons.volume_up, size: 18, color: WeChatTheme.bubbleText),
            const SizedBox(width: 6),
          ],
          Text(
            '${message.voiceDuration}"',
            style: const TextStyle(fontSize: 14, color: WeChatTheme.bubbleText),
          ),
          if (isSelf) ...[
            const SizedBox(width: 6),
            const Icon(Icons.volume_up, size: 18, color: WeChatTheme.bubbleText),
          ],
        ],
      ),
    );
  }

  Widget _buildRedPacketBubble(bool isSelf) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(0),
      decoration: BoxDecoration(
        color: isSelf ? WeChatTheme.bubbleSelf : WeChatTheme.bubbleOther,
        borderRadius: BorderRadius.circular(WeChatTheme.bubbleRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFA9D3B),
              borderRadius: BorderRadius.circular(WeChatTheme.bubbleRadius),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message.redPacketNote ?? '恭喜发财，大吉大利',
                        style: const TextStyle(fontSize: 13, color: Color(0xFFFFF5E0)),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '微信红包',
                        style: TextStyle(fontSize: 10, color: Color(0xFFD4A76A)),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.card_giftcard, size: 30, color: Color(0xFFFFF5E0)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: const Row(
              children: [
                Text(
                  '已领取',
                  style: TextStyle(fontSize: 11, color: WeChatTheme.textTertiary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransferBubble(bool isSelf) {
    return Container(
      width: 200,
      decoration: BoxDecoration(
        color: isSelf ? WeChatTheme.bubbleSelf : WeChatTheme.bubbleOther,
        borderRadius: BorderRadius.circular(WeChatTheme.bubbleRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFA9D3B),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Icon(Icons.swap_horiz, size: 20, color: Colors.white),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '¥${message.transferAmount?.toStringAsFixed(2) ?? "0.00"}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: WeChatTheme.textPrimary,
                        ),
                      ),
                      if (message.transferNote != null)
                        Text(
                          message.transferNote!,
                          style: const TextStyle(fontSize: 11, color: WeChatTheme.textSecondary),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: WeChatTheme.divider, width: 0.5)),
            ),
            child: const Row(
              children: [
                Text(
                  '微信转账',
                  style: TextStyle(fontSize: 11, color: WeChatTheme.textTertiary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSystemMessage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.06),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            message.content,
            style: const TextStyle(fontSize: 12, color: WeChatTheme.bubbleSystem),
          ),
        ),
      ),
    );
  }
}
