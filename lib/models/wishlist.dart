import 'value_tier.dart';

class Wishlist {
  final String id;
  final String userId;
  final String category;
  final ValueTier minTier;

  Wishlist({
    this.id = '',
    this.userId = '',
    this.category = '',
    this.minTier = ValueTier.trinket,
  });

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'category': category,
        'min_tier': minTier.dbValue,
      };
}
