import 'package:flutter/material.dart';
import '../models/fake_message.dart';
import '../models/phone_status.dart';
import '../theme/wechat_theme.dart';
import 'wechat_status_bar.dart';
import 'chat_message_bubble.dart';

/// iPhone 手机模拟器，内含微信聊天界面
class IPhoneMockup extends StatelessWidget {
  final PhoneStatus phoneStatus;
  final String contactName;
  final String contactAvatar;
  final int contactAvatarColor;
  final String? contactImagePath;
  final String myAvatar;
  final int myAvatarColor;
  final String? myImagePath;
  final List<FakeMessage> messages;
  final bool showInputBar;
  final GlobalKey repaintKey;

  const IPhoneMockup({
    super.key,
    required this.phoneStatus,
    required this.contactName,
    this.contactAvatar = '😊',
    this.contactAvatarColor = 0,
    this.contactImagePath,
    this.myAvatar = '😄',
    this.myAvatarColor = 1,
    this.myImagePath,
    required this.messages,
    this.showInputBar = true,
    required this.repaintKey,
  });

  @override
  Widget build(BuildContext context) {
    // iPhone 8 尺寸比例: 375 x 667
    const phoneWidth = 280.0;
    const phoneHeight = 560.0;
    const borderRadius = 36.0;

    return Center(
      child: Container(
        width: phoneWidth + 16,
        height: phoneHeight + 16,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(borderRadius + 8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: RepaintBoundary(
            key: repaintKey,
            child: Container(
              width: phoneWidth,
              height: phoneHeight,
              color: WeChatTheme.chatBg,
              child: Column(
                children: [
                  // iPhone 系统状态栏
                  IPhoneStatusBar(
                    time: phoneStatus.time,
                    signalStrength: phoneStatus.signalStrength,
                    wifiStrength: phoneStatus.wifiStrength,
                    batteryLevel: phoneStatus.batteryLevel,
                    isCharging: phoneStatus.isCharging,
                    carrier: phoneStatus.carrier,
                  ),
                  // 微信导航栏
                  _buildWeChatNavBar(),
                  // 消息列表
                  Expanded(child: _buildMessageList()),
                  // 底部输入栏
                  if (showInputBar) _buildInputBar(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeChatNavBar() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        color: WeChatTheme.chatHeaderBg,
        border: Border(bottom: BorderSide(color: WeChatTheme.divider, width: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.arrow_back_ios, size: 16, color: WeChatTheme.textPrimary),
          const SizedBox(width: 4),
          const Icon(Icons.keyboard_arrow_left, size: 12, color: WeChatTheme.textPrimary),
          const Spacer(),
          Text(
            contactName,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: WeChatTheme.chatHeaderText,
            ),
          ),
          const Spacer(),
          const Icon(Icons.more_horiz, size: 20, color: WeChatTheme.textPrimary),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    if (messages.isEmpty) {
      return const Center(
        child: Text('暂无消息', style: TextStyle(fontSize: 14, color: WeChatTheme.textTertiary)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final msg = messages[index];
        // 判断是否显示头像 (同一个人连续消息只显示第一个)
        final showAvatar = index == 0 ||
            messages[index - 1].senderId != msg.senderId ||
            messages[index - 1].type == FakeMessageType.system;

        return ChatMessageBubble(
          message: msg,
          senderAvatar: msg.isSelf ? myAvatar : contactAvatar,
          senderAvatarColor: msg.isSelf ? myAvatarColor : contactAvatarColor,
          senderImagePath: msg.isSelf ? myImagePath : contactImagePath,
          showAvatar: showAvatar && msg.type != FakeMessageType.system,
        );
      },
    );
  }

  Widget _buildInputBar() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        color: WeChatTheme.inputBg,
        border: Border(top: BorderSide(color: WeChatTheme.divider, width: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.mic, size: 24, color: WeChatTheme.textSecondary),
          const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 32,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: WeChatTheme.inputBorder, width: 0.5),
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.emoji_emotions_outlined, size: 24, color: WeChatTheme.textSecondary),
          const SizedBox(width: 6),
          const Icon(Icons.add_circle_outline, size: 24, color: WeChatTheme.textSecondary),
        ],
      ),
    );
  }
}

// 添加 senderId 扩展用于消息列表判断
extension _FakeMessageSenderId on FakeMessage {
  String get senderId => isSelf ? 'me' : 'other';
}
