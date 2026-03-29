import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/match.dart';

class MatchRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<Match> createMatch(Match match) async {
    final response =
        await _client.from('matches').insert(match.toJson()).select().single();
    return Match.fromJson(response);
  }

  Future<List<Match>> getMatchesForUser(String userId) async {
    final response = await _client
        .from('matches')
        .select()
        .or('user_a_id.eq.$userId,user_b_id.eq.$userId');
    return (response as List).map((e) => Match.fromJson(e)).toList();
  }

  Future<void> updateMatchStatus(String matchId, String status) async {
    await _client
        .from('matches')
        .update({'status': status}).eq('id', matchId);
  }
}
