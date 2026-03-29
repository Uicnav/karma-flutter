import 'value_tier.dart';

class Item {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final ValueTier tier;
  final String category;
  final List<String> imageUrls;
  final String status;
  final int karmaValue;

  Item({
    this.id = '',
    this.userId = '',
    this.title = '',
    this.description,
    this.tier = ValueTier.trinket,
    this.category = '',
    this.imageUrls = const [],
    this.status = 'active',
    this.karmaValue = 0,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        id: json['id'] ?? '',
        userId: json['user_id'] ?? '',
        title: json['title'] ?? '',
        description: json['description'],
        tier: ValueTier.fromDbValue(json['tier'] ?? 'trinket'),
        category: json['category'] ?? '',
        imageUrls: List<String>.from(json['image_urls'] ?? []),
        status: json['status'] ?? 'active',
        karmaValue: json['karma_value'] ?? 0,
      );

  Map<String, dynamic> toInsertJson() => {
        'user_id': userId,
        'title': title,
        if (description != null) 'description': description,
        'tier': tier.dbValue,
        'category': category,
        'image_urls': imageUrls,
        'status': status,
        'karma_value': karmaValue,
      };
}
