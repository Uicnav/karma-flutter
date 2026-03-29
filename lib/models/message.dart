class Message {
  final String id;
  final String matchId;
  final String senderId;
  final String content;

  Message({
    this.id = '',
    this.matchId = '',
    this.senderId = '',
    this.content = '',
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        id: json['id'] ?? '',
        matchId: json['match_id'] ?? '',
        senderId: json['sender_id'] ?? '',
        content: json['content'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'match_id': matchId,
        'sender_id': senderId,
        'content': content,
      };
}
