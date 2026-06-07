import 'package:flutter/material.dart';
import '../models/fake_message.dart';

class MessageEditor extends StatefulWidget {
  final Function(FakeMessage) onAdd;

  const MessageEditor({super.key, required this.onAdd});

  @override
  State<MessageEditor> createState() => _MessageEditorState();
}

class _MessageEditorState extends State<MessageEditor> {
  FakeMessageType _type = FakeMessageType.text;
  bool _isSelf = false;
  final _contentController = TextEditingController();
  final _noteController = TextEditingController();
  final _amountController = TextEditingController();
  int _voiceDuration = 5;

  @override
  void dispose() {
    _contentController.dispose();
    _noteController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('添加消息', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        // 类型选择
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: FakeMessageType.values.map((t) {
            final label = _typeLabel(t);
            final selected = _type == t;
            return ChoiceChip(
              label: Text(label, style: TextStyle(fontSize: 12, color: selected ? Colors.white : null)),
              selected: selected,
              selectedColor: const Color(0xFF07C160),
              onSelected: (_) => setState(() => _type = t),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        // 发送方选择
        Row(
          children: [
            const Text('发送方: ', style: TextStyle(fontSize: 13)),
            ChoiceChip(
              label: const Text('对方', style: TextStyle(fontSize: 12)),
              selected: !_isSelf,
              selectedColor: const Color(0xFF07C160),
              onSelected: (_) => setState(() => _isSelf = false),
            ),
            const SizedBox(width: 6),
            ChoiceChip(
              label: const Text('我', style: TextStyle(fontSize: 12)),
              selected: _isSelf,
              selectedColor: const Color(0xFF07C160),
              onSelected: (_) => setState(() => _isSelf = true),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // 内容输入
        _buildContentFields(),
        const SizedBox(height: 10),
        // 添加按钮
        SizedBox(
          width: double.infinity,
          height: 34,
          child: ElevatedButton.icon(
            onPressed: _addMessage,
            icon: const Icon(Icons.add, size: 16),
            label: const Text('添加消息', style: TextStyle(fontSize: 13)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF07C160),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContentFields() {
    switch (_type) {
      case FakeMessageType.text:
        return TextField(
          controller: _contentController,
          decoration: const InputDecoration(
            hintText: '输入消息内容...',
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            border: OutlineInputBorder(),
          ),
          maxLines: null,
        );
      case FakeMessageType.image:
        return TextField(
          controller: _contentController,
          decoration: const InputDecoration(
            hintText: '图片描述 (可选)',
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            border: OutlineInputBorder(),
          ),
        );
      case FakeMessageType.voice:
        return Row(
          children: [
            const Text('时长: ', style: TextStyle(fontSize: 13)),
            Expanded(
              child: Slider(
                value: _voiceDuration.toDouble(),
                min: 1,
                max: 60,
                divisions: 59,
                label: '${_voiceDuration}秒',
                activeColor: const Color(0xFF07C160),
                onChanged: (v) => setState(() => _voiceDuration = v.round()),
              ),
            ),
            Text('${_voiceDuration}"', style: const TextStyle(fontSize: 13)),
          ],
        );
      case FakeMessageType.redPacket:
        return TextField(
          controller: _noteController,
          decoration: const InputDecoration(
            hintText: '红包备注 (如: 恭喜发财)',
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            border: OutlineInputBorder(),
          ),
        );
      case FakeMessageType.transfer:
        return Column(
          children: [
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: '转账金额',
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                hintText: '转账备注 (可选)',
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                border: OutlineInputBorder(),
              ),
            ),
          ],
        );
      case FakeMessageType.system:
        return TextField(
          controller: _contentController,
          decoration: const InputDecoration(
            hintText: '系统消息内容...',
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            border: OutlineInputBorder(),
          ),
        );
    }
  }

  String _typeLabel(FakeMessageType t) {
    switch (t) {
      case FakeMessageType.text:
        return '文字';
      case FakeMessageType.image:
        return '图片';
      case FakeMessageType.voice:
        return '语音';
      case FakeMessageType.redPacket:
        return '红包';
      case FakeMessageType.transfer:
        return '转账';
      case FakeMessageType.system:
        return '系统';
    }
  }

  void _addMessage() {
    final msg = FakeMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      content: _contentController.text.isEmpty ? '...' : _contentController.text,
      type: _type,
      isSelf: _isSelf,
      voiceDuration: _voiceDuration,
      transferAmount: double.tryParse(_amountController.text),
      transferNote: _noteController.text.isEmpty ? null : _noteController.text,
      redPacketNote: _noteController.text.isEmpty ? null : _noteController.text,
      imageDesc: _contentController.text.isEmpty ? null : _contentController.text,
    );
    widget.onAdd(msg);
    _contentController.clear();
    _noteController.clear();
    _amountController.clear();
  }
}
