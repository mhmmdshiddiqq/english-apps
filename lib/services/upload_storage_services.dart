import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

class UploadStorageServices {
  final SupabaseClient _supabaseClient = Supabase.instance.client;

  Future<String?> uploadImage(File image) async {
    try {
      final fileBytes = await image.readAsBytes();
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.png';

      await _supabaseClient.storage
          .from('images')
          .uploadBinary(
            fileName,
            fileBytes,
            fileOptions: FileOptions(upsert: true),
          );

      final publicUrl = _supabaseClient.storage
          .from('images')
          .getPublicUrl(fileName);
      return publicUrl;
    } catch (e) {
      rethrow;
    }
  }
}
