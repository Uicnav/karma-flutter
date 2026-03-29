class Match {
  final String id;
  final String userAId;
  final String userBId;
  final String itemAId;
  final String itemBId;
  final int karmaDelta;
  final String status;

  Match({
    this.id = '',
    this.userAId = '',
    this.userBId = '',
    this.itemAId = '',
    this.itemBId = '',
    this.karmaDelta = 0,
    this.status = 'pending',
  });

  factory Match.fromJson(Map<String, dynamic> json) => Match(
        id: json['id'] ?? '',
        userAId: json['user_a_id'] ?? '',
        userBId: json['user_b_id'] ?? '',
        itemAId: json['item_a_id'] ?? '',
        itemBId: json['item_b_id'] ?? '',
        karmaDelta: json['karma_delta'] ?? 0,
        status: json['status'] ?? 'pending',
      );

  Map<String, dynamic> toJson() => {
        'user_a_id': userAId,
        'user_b_id': userBId,
        'item_a_id': itemAId,
        'item_b_id': itemBId,
        'karma_delta': karmaDelta,
        'status': status,
      };
}
