import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/message.dart';

class MessageRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<Message> sendMessage(Message message) async {
    final response = await _client
        .from('messages')
        .insert(message.toJson())
        .select()
        .single();
    return Message.fromJson(response);
  }

  Future<List<Message>> getMessages(String matchId) async {
    final response = await _client
        .from('messages')
        .select()
        .eq('match_id', matchId)
        .order('created_at', ascending: true);
    return (response as List).map((e) => Message.fromJson(e)).toList();
  }
}
