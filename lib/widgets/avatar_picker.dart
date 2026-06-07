import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class AvatarPicker extends StatelessWidget {
  final String currentEmoji;
  final int currentColor;
  final String? currentImagePath;
  final Function(String) onEmojiChanged;
  final Function(int) onColorChanged;
  final Function(String?) onImageChanged;

  static const List<String> emojis = [
    '😊', '😄', '😎', '🥰', '😇', '🤩', '😋', '🤪',
    '🙂', '🤗', '🐱', '🐶', '🦊', '🐼', '🐨', '🦁',
    '🌸', '🌹', '🍀', '🌙', '⭐', '🔥', '💎', '🎵',
    '👤', '👨', '👩', '🧑', '👦', '👧', '🧒', '👶',
  ];

  static const List<Color> colors = [
    Color(0xFF7CB3F0),
    Color(0xFFF07C7C),
    Color(0xFF7CF0A8),
    Color(0xFFF0D87C),
    Color(0xFFB47CF0),
    Color(0xFFF07CB4),
    Color(0xFF7CE8F0),
    Color(0xFFF0A87C),
  ];

  const AvatarPicker({
    super.key,
    required this.currentEmoji,
    required this.currentColor,
    this.currentImagePath,
    required this.onEmojiChanged,
    required this.onColorChanged,
    required this.onImageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = currentImagePath != null && currentImagePath!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 预览
        Center(
          child: GestureDetector(
            onTap: () => _showImageSourceDialog(context),
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: hasImage ? null : colors[currentColor % colors.length],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE0E0E0), width: 0.5),
                image: hasImage && File(currentImagePath!).existsSync()
                    ? DecorationImage(
                        image: FileImage(File(currentImagePath!)),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: hasImage
                  ? Stack(
                      children: [
                        if (!File(currentImagePath!).existsSync())
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.broken_image, size: 24, color: Colors.red.withOpacity(0.6)),
                                const SizedBox(height: 2),
                                const Text('文件不存在', style: TextStyle(fontSize: 8, color: Colors.red)),
                              ],
                            ),
                          ),
                        Positioned(
                          right: 2,
                          bottom: 2,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Icon(Icons.edit, size: 10, color: Colors.white),
                          ),
                        ),
                      ],
                    )
                  : Center(
                      child: Text(currentEmoji, style: const TextStyle(fontSize: 30)),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 6),

        // 自定义图片上传区
        _buildImageUploadSection(context),
        const SizedBox(height: 10),

        // Emoji 选择
        const Text('头像表情', style: TextStyle(fontSize: 12, color: Color(0xFF666666))),
        const SizedBox(height: 4),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: emojis.map((e) {
            final selected = !hasImage && e == currentEmoji;
            return GestureDetector(
              onTap: () {
                onImageChanged(null); // 清除自定义图片
                onEmojiChanged(e);
              },
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: selected ? const Color(0xFF07C160).withOpacity(0.15) : null,
                  borderRadius: BorderRadius.circular(4),
                  border: selected ? Border.all(color: const Color(0xFF07C160), width: 1.5) : null,
                ),
                child: Center(child: Text(e, style: const TextStyle(fontSize: 18))),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),

        // 颜色选择
        const Text('背景颜色', style: TextStyle(fontSize: 12, color: Color(0xFF666666))),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: List.generate(colors.length, (i) {
            final selected = !hasImage && i == currentColor;
            return GestureDetector(
              onTap: () {
                if (hasImage) onImageChanged(null);
                onColorChanged(i);
              },
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: colors[i],
                  shape: BoxShape.circle,
                  border: selected
                      ? Border.all(color: const Color(0xFF333333), width: 2)
                      : null,
                ),
                child: selected
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildImageUploadSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE8E8E8), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.photo_camera, size: 14, color: Color(0xFF07C160)),
              const SizedBox(width: 4),
              const Text('自定义头像图片', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
              const Spacer(),
              if (currentImagePath != null && currentImagePath!.isNotEmpty)
                GestureDetector(
                  onTap: () => onImageChanged(null),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFA5151).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('清除', style: TextStyle(fontSize: 10, color: Color(0xFFFA5151))),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          // 路径输入框
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 30,
                  child: TextField(
                    controller: TextEditingController(text: currentImagePath ?? ''),
                    decoration: const InputDecoration(
                      hintText: '拖入图片文件路径...',
                      hintStyle: TextStyle(fontSize: 11),
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    style: const TextStyle(fontSize: 11),
                    onSubmitted: (v) => onImageChanged(v.isEmpty ? null : v),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // 浏览按钮
              SizedBox(
                height: 30,
                child: ElevatedButton.icon(
                  onPressed: () => _pickImageFile(context),
                  icon: const Icon(Icons.folder_open, size: 14),
                  label: const Text('浏览', style: TextStyle(fontSize: 11)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF07C160),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                ),
              ),
            ],
          ),
          // 预览选中的图片
          if (currentImagePath != null && currentImagePath!.isNotEmpty) ...[
            const SizedBox(height: 6),
            _buildImagePreview(),
          ],
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    final file = File(currentImagePath!);
    if (!file.existsSync()) {
      return Container(
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF0F0),
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Center(
          child: Text('⚠️ 文件不存在，请检查路径', style: TextStyle(fontSize: 10, color: Color(0xFFFA5151))),
        ),
      );
    }

    return Container(
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFE0E0E0), width: 0.5),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              bottomLeft: Radius.circular(4),
            ),
            child: Image.file(
              file,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              errorBuilder: (ctx, err, stack) => Container(
                width: 60,
                height: 60,
                color: const Color(0xFFF0F0F0),
                child: const Icon(Icons.error, color: Colors.red, size: 20),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  currentImagePath!.split('/').last,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '✓ 图片已加载',
                  style: TextStyle(fontSize: 10, color: Colors.green[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _pickImageFile(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        dialogTitle: '选择头像图片',
      );

      if (result != null && result.files.isNotEmpty) {
        final path = result.files.first.path;
        if (path != null && path.isNotEmpty) {
          onImageChanged(path);
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('选择文件失败: $e'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _showImageSourceDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('选择头像', style: TextStyle(fontSize: 14)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF07C160)),
              title: const Text('上传图片', style: TextStyle(fontSize: 13)),
              subtitle: const Text('从本地选择图片文件', style: TextStyle(fontSize: 11)),
              onTap: () {
                Navigator.pop(ctx);
                _pickImageFile(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.emoji_emotions, color: Color(0xFF07C160)),
              title: const Text('使用 Emoji', style: TextStyle(fontSize: 13)),
              subtitle: const Text('从下方表情列表选择', style: TextStyle(fontSize: 11)),
              onTap: () {
                Navigator.pop(ctx);
                onImageChanged(null);
              },
            ),
          ],
        ),
      ),
    );
  }
}
