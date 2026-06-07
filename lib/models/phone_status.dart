class PhoneStatus {
  String carrier; // 运营商名称
  int batteryLevel; // 0-100
  int signalStrength; // 0-4
  int wifiStrength; // 0-3
  String time; // 显示的时间 "12:30"
  bool isCharging; // 是否充电中

  PhoneStatus({
    this.carrier = '中国移动',
    this.batteryLevel = 85,
    this.signalStrength = 4,
    this.wifiStrength = 3,
    this.time = '12:30',
    this.isCharging = false,
  });
}
