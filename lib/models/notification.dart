class AppNotification {
  final String id;
  final String userId;
  final String type;
  final String title;
  final String? body;
  final String? relatedSwipeId;
  final String? relatedUserId;
  final String? relatedItemId;
  final bool isRead;

  AppNotification({
    this.id = '',
    this.userId = '',
    this.type = '',
    this.title = '',
    this.body,
    this.relatedSwipeId,
    this.relatedUserId,
    this.relatedItemId,
    this.isRead = false,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] ?? '',
        userId: json['user_id'] ?? '',
        type: json['type'] ?? '',
        title: json['title'] ?? '',
        body: json['body'],
        relatedSwipeId: json['related_swipe_id'],
        relatedUserId: json['related_user_id'],
        relatedItemId: json['related_item_id'],
        isRead: json['is_read'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'type': type,
        'title': title,
        if (body != null) 'body': body,
        if (relatedSwipeId != null) 'related_swipe_id': relatedSwipeId,
        if (relatedUserId != null) 'related_user_id': relatedUserId,
        if (relatedItemId != null) 'related_item_id': relatedItemId,
        'is_read': isRead,
      };
}
