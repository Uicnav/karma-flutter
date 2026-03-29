import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/swipe.dart';

class SwipeRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<Swipe> createSwipe(Swipe swipe) async {
    final response =
        await _client.from('swipes').insert(swipe.toJson()).select().single();
    return Swipe.fromJson(response);
  }

  Future<List<String>> getSwipedItemIds(String userId) async {
    final response =
        await _client.from('swipes').select().eq('swiper_id', userId);
    return (response as List).map((e) => e['item_id'] as String).toList();
  }

  Future<Swipe?> findReciprocalLike(
      String itemOwnerId, String swiperId) async {
    final response = await _client
        .from('swipes')
        .select()
        .eq('swiper_id', itemOwnerId)
        .eq('item_owner_id', swiperId)
        .eq('direction', 'like')
        .limit(1)
        .maybeSingle();
    if (response == null) return null;
    return Swipe.fromJson(response);
  }

  Future<List<Swipe>> getLikesForUser(String userId) async {
    final response = await _client
        .from('swipes')
        .select()
        .eq('item_owner_id', userId)
        .eq('direction', 'like');
    return (response as List).map((e) => Swipe.fromJson(e)).toList();
  }
}
