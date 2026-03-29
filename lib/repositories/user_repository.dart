import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user.dart';

class UserRepository {
  final SupabaseClient _client = Supabase.instance.client;
  String? _cachedUserId;

  Future<String> getCurrentUserId() async {
    if (_cachedUserId != null) return _cachedUserId!;
    final user = await getCurrentUser();
    if (user == null) throw Exception('No user profile found');
    _cachedUserId = user.id;
    return user.id;
  }

  Future<AppUser?> getCurrentUser() async {
    final authUser = _client.auth.currentUser;
    if (authUser == null) return null;
    final response = await _client
        .from('users')
        .select()
        .eq('auth_id', authUser.id)
        .maybeSingle();
    if (response == null) return null;
    return AppUser.fromJson(response);
  }

  Future<AppUser> createUser(AppUser user) async {
    final response =
        await _client.from('users').insert(user.toJson()).select().single();
    return AppUser.fromJson(response);
  }

  Future<AppUser?> getUserById(String userId) async {
    final response =
        await _client.from('users').select().eq('id', userId).maybeSingle();
    if (response == null) return null;
    return AppUser.fromJson(response);
  }

  Future<List<AppUser>> getUsersByIds(List<String> userIds) async {
    if (userIds.isEmpty) return [];
    final response =
        await _client.from('users').select().inFilter('id', userIds);
    return (response as List).map((e) => AppUser.fromJson(e)).toList();
  }

  Future<AppUser> updateUser(
      String userId, Map<String, dynamic> updates) async {
    final response = await _client
        .from('users')
        .update(updates)
        .eq('id', userId)
        .select()
        .single();
    return AppUser.fromJson(response);
  }
}
