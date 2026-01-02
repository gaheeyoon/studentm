import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class PostRepository {
  final _supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getPosts({String? category}) async {
    var query = _supabase
        .from('posts')
        .select('*, profiles(name), attachments(*)');
    
    if (category != null && category != '전체') {
      query = query.eq('category', category);
    }

    final response = await query.order('is_pinned', ascending: false).order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> createPost({
    required String title,
    required String content,
    required String category,
    bool isPinned = false,
    List<File>? files,
  }) async {
    final userId = _supabase.auth.currentUser!.id;
    
    // 1. Create Post
    final postResponse = await _supabase.from('posts').insert({
      'author_id': userId,
      'title': title,
      'content': content,
      'category': category,
      'is_pinned': isPinned,
    }).select().single();

    final postId = postResponse['id'];

    // 2. Upload Files
    if (files != null && files.isNotEmpty) {
      for (var file in files) {
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
        final filePath = 'posts/$postId/$fileName';
        
        await _supabase.storage.from('attachments').upload(filePath, file);
        
        await _supabase.from('attachments').insert({
          'post_id': postId,
          'file_name': file.path.split('/').last,
          'file_path': filePath,
          'file_size': await file.length(),
          'mime_type': 'application/octet-stream', // Should handle properly
        });
      }
    }
  }

  Future<void> deletePost(String postId) async {
    // Files will be cleaned up via storage management or manual loop
    await _supabase.from('posts').delete().eq('id', postId);
  }
}
