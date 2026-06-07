import 'dart:ui' as ui;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:file_picker/file_picker.dart';
import 'models/fake_message.dart';
import 'models/phone_status.dart';
import 'theme/wechat_theme.dart';
import 'widgets/iphone_mockup.dart';
import 'widgets/control_panel.dart';

void main() {
  runApp(const WeChatFakeApp());
}

class WeChatFakeApp extends StatelessWidget {
  const WeChatFakeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '微信对话生成器',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: WeChatTheme.primaryGreen,
        fontFamily: 'PingFang SC',
        scaffoldBackgroundColor: const Color(0xFFEEEEEE),
      ),
      home: const WeChatFakeHome(),
    );
  }
}

class WeChatFakeHome extends StatefulWidget {
  const WeChatFakeHome({super.key});

  @override
  State<WeChatFakeHome> createState() => _WeChatFakeHomeState();
}

class _WeChatFakeHomeState extends State<WeChatFakeHome> {
  final GlobalKey _repaintKey = GlobalKey();

  // 手机状态
  PhoneStatus _phoneStatus = PhoneStatus();

  // 联系人
  String _contactName = '张三';
  String _contactAvatar = '😊';
  int _contactAvatarColor = 0;
  String? _contactImagePath;

  // 我
  String _myName = '我';
  String _myAvatar = '😄';
  int _myAvatarColor = 1;
  String? _myImagePath;

  // 消息
  final List<FakeMessage> _messages = [
    FakeMessage(
      id: 'msg_1',
      content: '你好啊，最近怎么样？',
      type: FakeMessageType.text,
      isSelf: false,
    ),
    FakeMessage(
      id: 'msg_2',
      content: '挺好的，你呢？',
      type: FakeMessageType.text,
      isSelf: true,
    ),
    FakeMessage(
      id: 'msg_3',
      content: '我也还不错，周末有空一起吃饭吗？',
      type: FakeMessageType.text,
      isSelf: false,
    ),
  ];

  // 聊天设置
  bool _showInputBar = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // 左侧: iPhone Mockup
          Expanded(
            flex: 4,
            child: Container(
              color: const Color(0xFFE0E0E0),
              child: IPhoneMockup(
                phoneStatus: _phoneStatus,
                contactName: _contactName,
                contactAvatar: _contactAvatar,
                contactAvatarColor: _contactAvatarColor,
                contactImagePath: _contactImagePath,
                myAvatar: _myAvatar,
                myAvatarColor: _myAvatarColor,
                myImagePath: _myImagePath,
                messages: _messages,
                showInputBar: _showInputBar,
                repaintKey: _repaintKey,
              ),
            ),
          ),
          // 右侧: 控制面板
          Expanded(
            flex: 5,
            child: ControlPanel(
              phoneStatus: _phoneStatus,
              contactName: _contactName,
              contactAvatar: _contactAvatar,
              contactAvatarColor: _contactAvatarColor,
              contactImagePath: _contactImagePath,
              myName: _myName,
              myAvatar: _myAvatar,
              myAvatarColor: _myAvatarColor,
              myImagePath: _myImagePath,
              messages: _messages,
              showInputBar: _showInputBar,
              onContactNameChanged: (v) => setState(() => _contactName = v),
              onContactAvatarChanged: (emoji, color, imgPath) => setState(() {
                _contactAvatar = emoji;
                _contactAvatarColor = color;
                _contactImagePath = imgPath;
              }),
              onMyNameChanged: (v) => setState(() => _myName = v),
              onMyAvatarChanged: (emoji, color, imgPath) => setState(() {
                _myAvatar = emoji;
                _myAvatarColor = color;
                _myImagePath = imgPath;
              }),
              onPhoneStatusChanged: (ps) => setState(() => _phoneStatus = ps),
              onMessageAdded: (msg) => setState(() => _messages.add(msg)),
              onMessageDeleted: (index) => setState(() => _messages.removeAt(index)),
              onMessageReordered: (oldIndex, newIndex) => setState(() {
                if (newIndex > oldIndex) newIndex--;
                final msg = _messages.removeAt(oldIndex);
                _messages.insert(newIndex, msg);
              }),
              onShowInputBarChanged: (v) => setState(() => _showInputBar = v),
              onExport: _exportScreenshot,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportScreenshot() async {
    try {
      final boundary = _repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        _showError('无法获取截图区域');
        return;
      }

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        _showError('截图编码失败');
        return;
      }

      final pngBytes = byteData.buffer.asUint8List();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final defaultName = 'wechat_fake_$timestamp.png';

      String? savePath;

      // 方案1: 尝试 saveFile 对话框
      try {
        savePath = await FilePicker.platform.saveFile(
          dialogTitle: '保存微信对话截图',
          fileName: defaultName,
        );
      } catch (_) {
        savePath = null;
      }

      // 方案2: saveFile 失败时，用目录选择器让用户选目录
      if (savePath == null) {
        try {
          final dir = await FilePicker.platform.getDirectoryPath(
            dialogTitle: '选择截图保存位置',
          );
          if (dir != null) {
            savePath = '$dir/$defaultName';
          }
        } catch (_) {
          savePath = null;
        }
      }

      // 方案3: 两种都失败，保存到桌面
      if (savePath == null) {
        final desktop = Platform.environment['HOME'] ?? '/tmp';
        savePath = '$desktop/Desktop/$defaultName';
      }

      final file = File(savePath);
      await file.writeAsBytes(pngBytes);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('截图已保存到: $savePath'),
            backgroundColor: WeChatTheme.primaryGreen,
            action: SnackBarAction(
              label: '打开文件夹',
              textColor: Colors.white,
              onPressed: () {
                Process.run('open', ['-R', savePath!]);
              },
            ),
          ),
        );
      }
    } catch (e) {
      _showError('导出失败: $e');
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }
}
