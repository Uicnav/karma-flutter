import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<String> uploadItemImage(
      String userId, Uint8List imageBytes, String fileName) async {
    final path = 'items/$userId/$fileName';
    await _client.storage.from('item-images').uploadBinary(
          path,
          imageBytes,
          fileOptions: const FileOptions(upsert: true),
        );
    return _client.storage.from('item-images').getPublicUrl(path);
  }

  Future<String> uploadAvatar(String userId, Uint8List imageBytes) async {
    final path = 'avatars/$userId.jpg';
    await _client.storage.from('avatars').uploadBinary(
          path,
          imageBytes,
          fileOptions: const FileOptions(upsert: true),
        );
    return _client.storage.from('avatars').getPublicUrl(path);
  }
}
