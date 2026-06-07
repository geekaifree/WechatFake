import 'package:flutter/material.dart';
import '../models/fake_message.dart';
import '../models/phone_status.dart';
import 'message_editor.dart';
import 'avatar_picker.dart';

class ControlPanel extends StatelessWidget {
  final PhoneStatus phoneStatus;
  final String contactName;
  final String contactAvatar;
  final int contactAvatarColor;
  final String? contactImagePath;
  final String myName;
  final String myAvatar;
  final int myAvatarColor;
  final String? myImagePath;
  final List<FakeMessage> messages;
  final bool showInputBar;
  final Function(String) onContactNameChanged;
  final Function(String, int, String?) onContactAvatarChanged;
  final Function(String) onMyNameChanged;
  final Function(String, int, String?) onMyAvatarChanged;
  final Function(PhoneStatus) onPhoneStatusChanged;
  final Function(FakeMessage) onMessageAdded;
  final Function(int) onMessageDeleted;
  final Function(int, int) onMessageReordered;
  final Function(bool) onShowInputBarChanged;
  final VoidCallback onExport;

  const ControlPanel({
    super.key,
    required this.phoneStatus,
    required this.contactName,
    required this.contactAvatar,
    required this.contactAvatarColor,
    this.contactImagePath,
    required this.myName,
    required this.myAvatar,
    required this.myAvatarColor,
    this.myImagePath,
    required this.messages,
    required this.showInputBar,
    required this.onContactNameChanged,
    required this.onContactAvatarChanged,
    required this.onMyNameChanged,
    required this.onMyAvatarChanged,
    required this.onPhoneStatusChanged,
    required this.onMessageAdded,
    required this.onMessageDeleted,
    required this.onMessageReordered,
    required this.onShowInputBarChanged,
    required this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF5F5F5),
      child: Column(
        children: [
          // 标题栏
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Color(0xFFE8E8E8), width: 0.5)),
            ),
            child: const Row(
              children: [
                Icon(Icons.tune, size: 18, color: Color(0xFF07C160)),
                SizedBox(width: 8),
                Text('对话控制面板', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          // 内容区
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection('基本设置', Icons.person, _buildBasicSettings()),
                  const SizedBox(height: 16),
                  _buildSection('手机状态', Icons.phone_iphone, _buildPhoneStatus()),
                  const SizedBox(height: 16),
                  _buildSection('消息管理', Icons.chat_bubble_outline, _buildMessageSection(context)),
                  const SizedBox(height: 16),
                  _buildSection('聊天设置', Icons.settings, _buildChatSettings()),
                  const SizedBox(height: 16),
                  _buildExportButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, Widget child) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: const Color(0xFF07C160)),
              const SizedBox(width: 6),
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildBasicSettings() {
    return Column(
      children: [
        _buildTextField('对方昵称', contactName, onContactNameChanged),
        const SizedBox(height: 8),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text('对方头像', style: TextStyle(fontSize: 12, color: Color(0xFF666666))),
        ),
        const SizedBox(height: 4),
        AvatarPicker(
          currentEmoji: contactAvatar,
          currentColor: contactAvatarColor,
          currentImagePath: contactImagePath,
          onEmojiChanged: (e) => onContactAvatarChanged(e, contactAvatarColor, contactImagePath),
          onColorChanged: (c) => onContactAvatarChanged(contactAvatar, c, contactImagePath),
          onImageChanged: (img) => onContactAvatarChanged(contactAvatar, contactAvatarColor, img),
        ),
        const Divider(height: 20),
        _buildTextField('我的昵称', myName, onMyNameChanged),
        const SizedBox(height: 8),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text('我的头像', style: TextStyle(fontSize: 12, color: Color(0xFF666666))),
        ),
        const SizedBox(height: 4),
        AvatarPicker(
          currentEmoji: myAvatar,
          currentColor: myAvatarColor,
          currentImagePath: myImagePath,
          onEmojiChanged: (e) => onMyAvatarChanged(e, myAvatarColor, myImagePath),
          onColorChanged: (c) => onMyAvatarChanged(myAvatar, c, myImagePath),
          onImageChanged: (img) => onMyAvatarChanged(myAvatar, myAvatarColor, img),
        ),
      ],
    );
  }

  Widget _buildPhoneStatus() {
    return Column(
      children: [
        _buildTextField('运营商', phoneStatus.carrier, (v) {
          phoneStatus.carrier = v;
          onPhoneStatusChanged(phoneStatus);
        }),
        const SizedBox(height: 8),
        _buildSlider('电量', phoneStatus.batteryLevel.toDouble(), 0, 100, (v) {
          phoneStatus.batteryLevel = v.round();
          onPhoneStatusChanged(phoneStatus);
        }, suffix: '%'),
        const SizedBox(height: 8),
        _buildIntSlider('信号', phoneStatus.signalStrength.toDouble(), 0, 4, (v) {
          phoneStatus.signalStrength = v.round();
          onPhoneStatusChanged(phoneStatus);
        }, suffix: '格'),
        const SizedBox(height: 8),
        _buildIntSlider('WiFi', phoneStatus.wifiStrength.toDouble(), 0, 3, (v) {
          phoneStatus.wifiStrength = v.round();
          onPhoneStatusChanged(phoneStatus);
        }, suffix: '格'),
        const SizedBox(height: 8),
        _buildTextField('时间', phoneStatus.time, (v) {
          phoneStatus.time = v;
          onPhoneStatusChanged(phoneStatus);
        }),
        const SizedBox(height: 8),
        Row(
          children: [
            const Text('充电中', style: TextStyle(fontSize: 13)),
            const Spacer(),
            Switch(
              value: phoneStatus.isCharging,
              activeColor: const Color(0xFF07C160),
              onChanged: (v) {
                phoneStatus.isCharging = v;
                onPhoneStatusChanged(phoneStatus);
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMessageSection(BuildContext context) {
    return Column(
      children: [
        MessageEditor(onAdd: onMessageAdded),
        const SizedBox(height: 12),
        if (messages.isNotEmpty) ...[
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('消息列表', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          ),
          const SizedBox(height: 6),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: messages.length,
            onReorder: onMessageReordered,
            itemBuilder: (context, index) {
              final msg = messages[index];
              return Container(
                key: ValueKey(msg.id),
                margin: const EdgeInsets.only(bottom: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: msg.isSelf ? const Color(0xFFE8F8E0) : const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Icon(
                      msg.isSelf ? Icons.arrow_forward : Icons.arrow_back,
                      size: 14,
                      color: msg.isSelf ? const Color(0xFF07C160) : const Color(0xFF999999),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _messagePreview(msg),
                        style: const TextStyle(fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => onMessageDeleted(index),
                      child: const Icon(Icons.close, size: 16, color: Color(0xFFCCCCCC)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  String _messagePreview(FakeMessage msg) {
    switch (msg.type) {
      case FakeMessageType.text:
        return msg.content;
      case FakeMessageType.image:
        return '[图片] ${msg.imageDesc ?? ""}';
      case FakeMessageType.voice:
        return '[语音] ${msg.voiceDuration}"';
      case FakeMessageType.redPacket:
        return '[红包] ${msg.redPacketNote ?? ""}';
      case FakeMessageType.transfer:
        return '[转账] ¥${msg.transferAmount?.toStringAsFixed(2) ?? "0.00"}';
      case FakeMessageType.system:
        return '[系统] ${msg.content}';
    }
  }

  Widget _buildChatSettings() {
    return Column(
      children: [
        Row(
          children: [
            const Text('显示输入栏', style: TextStyle(fontSize: 13)),
            const Spacer(),
            Switch(
              value: showInputBar,
              activeColor: const Color(0xFF07C160),
              onChanged: onShowInputBarChanged,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExportButton() {
    return SizedBox(
      width: double.infinity,
      height: 40,
      child: ElevatedButton.icon(
        onPressed: onExport,
        icon: const Icon(Icons.camera_alt, size: 18),
        label: const Text('导出截图', style: TextStyle(fontSize: 14)),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF07C160),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String value, Function(String) onChanged) {
    return TextField(
      controller: TextEditingController(text: value)
        ..selection = TextSelection.collapsed(offset: value.length),
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        border: const OutlineInputBorder(),
        labelStyle: const TextStyle(fontSize: 12),
      ),
      style: const TextStyle(fontSize: 13),
      onChanged: onChanged,
    );
  }

  Widget _buildSlider(String label, double value, double min, double max,
      Function(double) onChanged, {String suffix = ''}) {
    return Row(
      children: [
        SizedBox(
          width: 36,
          child: Text(label, style: const TextStyle(fontSize: 13)),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            activeColor: const Color(0xFF07C160),
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 40,
          child: Text('${value.round()}$suffix', style: const TextStyle(fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildIntSlider(String label, double value, double min, double max,
      Function(double) onChanged, {String suffix = ''}) {
    return Row(
      children: [
        SizedBox(
          width: 36,
          child: Text(label, style: const TextStyle(fontSize: 13)),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: (max - min).round(),
            activeColor: const Color(0xFF07C160),
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 40,
          child: Text('${value.round()}$suffix', style: const TextStyle(fontSize: 13)),
        ),
      ],
    );
  }
}
