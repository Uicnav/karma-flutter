import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/notification.dart';

class NotificationRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<AppNotification> createNotification(
      AppNotification notification) async {
    final response = await _client
        .from('notifications')
        .insert(notification.toJson())
        .select()
        .single();
    return AppNotification.fromJson(response);
  }

  Future<List<AppNotification>> getUnreadNotifications(String userId) async {
    final response = await _client
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .eq('is_read', false)
        .order('created_at', ascending: false);
    return (response as List)
        .map((e) => AppNotification.fromJson(e))
        .toList();
  }

  Future<void> markAsRead(String notificationId) async {
    await _client
        .from('notifications')
        .update({'is_read': true}).eq('id', notificationId);
  }
}
