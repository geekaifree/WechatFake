enum FakeMessageType { text, image, voice, redPacket, transfer, system }

class FakeMessage {
  final String id;
  final String content;
  final FakeMessageType type;
  final bool isSelf; // true = 我发送的, false = 对方发送的
  final int voiceDuration; // 秒，仅语音消息
  final double? transferAmount; // 转账金额
  final String? transferNote; // 转账备注
  final String? redPacketNote; // 红包备注
  final String? imageDesc; // 图片描述

  FakeMessage({
    required this.id,
    required this.content,
    this.type = FakeMessageType.text,
    this.isSelf = false,
    this.voiceDuration = 0,
    this.transferAmount,
    this.transferNote,
    this.redPacketNote,
    this.imageDesc,
  });

  FakeMessage copyWith({
    String? id,
    String? content,
    FakeMessageType? type,
    bool? isSelf,
    int? voiceDuration,
    double? transferAmount,
    String? transferNote,
    String? redPacketNote,
    String? imageDesc,
  }) {
    return FakeMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      type: type ?? this.type,
      isSelf: isSelf ?? this.isSelf,
      voiceDuration: voiceDuration ?? this.voiceDuration,
      transferAmount: transferAmount ?? this.transferAmount,
      transferNote: transferNote ?? this.transferNote,
      redPacketNote: redPacketNote ?? this.redPacketNote,
      imageDesc: imageDesc ?? this.imageDesc,
    );
  }
}
