import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/item.dart';

class ItemRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Item>> getItemsByUser(String userId) async {
    final response =
        await _client.from('items').select().eq('user_id', userId);
    return (response as List).map((e) => Item.fromJson(e)).toList();
  }

  Future<Item?> getItemById(String itemId) async {
    final response =
        await _client.from('items').select().eq('id', itemId).maybeSingle();
    if (response == null) return null;
    return Item.fromJson(response);
  }

  Future<List<Item>> getActiveItemsByUser(String userId) async {
    final response = await _client
        .from('items')
        .select()
        .eq('user_id', userId)
        .eq('status', 'active');
    return (response as List).map((e) => Item.fromJson(e)).toList();
  }

  Future<Item> createItem(Item item) async {
    final response = await _client
        .from('items')
        .insert(item.toInsertJson())
        .select()
        .single();
    return Item.fromJson(response);
  }

  Future<void> updateItemStatus(String itemId, String status) async {
    await _client.from('items').update({'status': status}).eq('id', itemId);
  }
}
