class Swipe {
  final String id;
  final String swiperId;
  final String itemId;
  final String itemOwnerId;
  final String direction;
  final bool responded;

  Swipe({
    this.id = '',
    this.swiperId = '',
    this.itemId = '',
    this.itemOwnerId = '',
    this.direction = '',
    this.responded = false,
  });

  factory Swipe.fromJson(Map<String, dynamic> json) => Swipe(
        id: json['id'] ?? '',
        swiperId: json['swiper_id'] ?? '',
        itemId: json['item_id'] ?? '',
        itemOwnerId: json['item_owner_id'] ?? '',
        direction: json['direction'] ?? '',
        responded: json['responded'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'swiper_id': swiperId,
        'item_id': itemId,
        'item_owner_id': itemOwnerId,
        'direction': direction,
      };
}
