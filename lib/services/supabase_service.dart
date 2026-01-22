import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path/path.dart' as path;
import '../models/photo_model.dart';

class SupabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ================== UPLOAD PHOTO (NO LOGIN REQUIRED) ==================
  Future<void> uploadPhoto(File imageFile) async {
    final fileName = path.basename(imageFile.path);

    // ✅ unique path even without user login
    final storagePath =
        '${DateTime.now().millisecondsSinceEpoch}_$fileName';

    // 1️⃣ Upload to Storage
    final bytes = await imageFile.readAsBytes();

    await _supabase.storage
        .from('hidden-photos')
        .uploadBinary(
          storagePath,
          bytes,
          fileOptions: const FileOptions(upsert: false),
        );

    // 2️⃣ Insert metadata into DB (no user_id)
    await _supabase.from('hidden_photos').insert({
      'filename': fileName,
      'storage_path': storagePath,
    });
  }

  // ================== FETCH PHOTOS ==================
  Future<List<PhotoModel>> fetchPhotos() async {
    final response = await _supabase
        .from('hidden_photos')
        .select()
        .order('created_at', ascending: false);

    return response.map<PhotoModel>((e) => PhotoModel.fromMap(e)).toList();
  }

  // ================== GET IMAGE URL ==================
  String getPublicUrl(String storagePath) {
    return _supabase.storage
        .from('hidden-photos')
        .getPublicUrl(storagePath);
  }

  // ================== DELETE PHOTO (NO LOGIN REQUIRED) ==================
  Future<void> deletePhoto(PhotoModel photo) async {
    await _supabase.storage
        .from('hidden-photos')
        .remove([photo.storagePath]);

    await _supabase
        .from('hidden_photos')
        .delete()
        .eq('id', photo.id);
  }
}
