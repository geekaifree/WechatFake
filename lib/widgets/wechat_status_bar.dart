import 'package:flutter/material.dart';
import '../theme/wechat_theme.dart';

/// iPhone 系统状态栏 (顶部: 时间 + 信号 + WiFi + 电池)
class IPhoneStatusBar extends StatelessWidget {
  final String time;
  final int signalStrength; // 0-4
  final int wifiStrength; // 0-3
  final int batteryLevel; // 0-100
  final bool isCharging;
  final String carrier;

  const IPhoneStatusBar({
    super.key,
    required this.time,
    required this.signalStrength,
    required this.wifiStrength,
    required this.batteryLevel,
    this.isCharging = false,
    this.carrier = '中国移动',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      color: WeChatTheme.statusBarBg,
      child: Row(
        children: [
          // 时间
          Text(
            time,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: WeChatTheme.statusBarText,
            ),
          ),
          const SizedBox(width: 6),
          // 运营商
          Text(
            carrier,
            style: const TextStyle(
              fontSize: 10,
              color: WeChatTheme.statusBarText,
            ),
          ),
          const Spacer(),
          // 信号强度
          _buildSignalBars(),
          const SizedBox(width: 4),
          // WiFi
          _buildWifiIcon(),
          const SizedBox(width: 4),
          // 电池
          _buildBattery(),
        ],
      ),
    );
  }

  Widget _buildSignalBars() {
    return Row(
      children: List.generate(4, (index) {
        final active = index < signalStrength;
        return Container(
          width: 3,
          height: 5.0 + index * 2.0,
          margin: const EdgeInsets.only(right: 1),
          decoration: BoxDecoration(
            color: active ? WeChatTheme.statusBarText : WeChatTheme.statusBarText.withOpacity(0.25),
            borderRadius: BorderRadius.circular(0.5),
          ),
        );
      }),
    );
  }

  Widget _buildWifiIcon() {
    // 用自定义弧形模拟 WiFi 图标
    return Icon(
      _wifiIconData,
      size: 13,
      color: WeChatTheme.statusBarText,
    );
  }

  IconData get _wifiIconData {
    if (wifiStrength >= 3) return Icons.wifi;
    if (wifiStrength >= 2) return Icons.wifi;
    if (wifiStrength >= 1) return Icons.wifi;
    return Icons.wifi_off;
  }

  Widget _buildBattery() {
    return Row(
      children: [
        // 电池百分比
        Text(
          '$batteryLevel%',
          style: const TextStyle(
            fontSize: 10,
            color: WeChatTheme.statusBarText,
          ),
        ),
        const SizedBox(width: 2),
        // 电池图标 (自定义绘制)
        CustomPaint(
          size: const Size(22, 11),
          painter: _BatteryPainter(
            level: batteryLevel,
            isCharging: isCharging,
          ),
        ),
      ],
    );
  }
}

class _BatteryPainter extends CustomPainter {
  final int level;
  final bool isCharging;

  _BatteryPainter({required this.level, this.isCharging = false});

  @override
  void paint(Canvas canvas, Size size) {
    final outlinePaint = Paint()
      ..color = Colors.black.withOpacity(0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width - 3, size.height),
      const Radius.circular(2),
    );
    canvas.drawRRect(bodyRect, outlinePaint);

    // 电池头
    final capRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width - 2.5, size.height * 0.25, 2.5, size.height * 0.5),
      const Radius.circular(1),
    );
    final capPaint = Paint()
      ..color = Colors.black.withOpacity(0.85)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(capRect, capPaint);

    // 电量填充
    final fillWidth = (size.width - 5) * (level / 100.0).clamp(0.0, 1.0);
    if (fillWidth > 0) {
      final fillColor = level <= 20
          ? const Color(0xFFFA5151)
          : (isCharging ? const Color(0xFF07C160) : Colors.black.withOpacity(0.85));
      final fillRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(1.5, 1.5, fillWidth, size.height - 3),
        const Radius.circular(1),
      );
      final fillPaint = Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill;
      canvas.drawRRect(fillRect, fillPaint);

      // 充电闪电
      if (isCharging) {
        final boltPaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill;
        final path = Path()
          ..moveTo(size.width / 2 + 1, 1)
          ..lineTo(size.width / 2 - 2, size.height / 2 + 1)
          ..lineTo(size.width / 2, size.height / 2 + 1)
          ..lineTo(size.width / 2 - 1, size.height - 1)
          ..lineTo(size.width / 2 + 2, size.height / 2 - 1)
          ..lineTo(size.width / 2, size.height / 2 - 1)
          ..close();
        canvas.drawPath(path, boltPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BatteryPainter oldDelegate) {
    return oldDelegate.level != level || oldDelegate.isCharging != isCharging;
  }
}
