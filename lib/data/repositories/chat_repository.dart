import 'package:supabase_flutter/supabase_flutter.dart';

class ChatRepository {
  final _supabase = Supabase.instance.client;

  // Student: Request Chat
  Future<void> requestChat() async {
    final userId = _supabase.auth.currentUser!.id;
    
    // Find an admin (for simplicity, we assume there's at least one admin)
    final adminResponse = await _supabase
        .from('profiles')
        .select('id')
        .eq('role', 'admin')
        .limit(1)
        .maybeSingle();
    
    if (adminResponse == null) throw Exception('상담 가능한 선생님이 없습니다.');

    await _supabase.from('chat_rooms').insert({
      'student_id': userId,
      'admin_id': adminResponse['id'],
      'status': 'waiting',
    });
  }

  // Real-time Messages
  Stream<List<Map<String, dynamic>>> getMessages(String roomId) {
    return _supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('room_id', roomId)
        .order('created_at', ascending: true);
  }

  Future<void> sendMessage(String roomId, String content) async {
    final userId = _supabase.auth.currentUser!.id;
    await _supabase.from('messages').insert({
      'room_id': roomId,
      'sender_id': userId,
      'content': content,
    });
    
    // Update room's updated_at
    await _supabase.from('chat_rooms').update({
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', roomId);
  }

  // Admin: List Rooms
  Future<List<Map<String, dynamic>>> getChatRooms() async {
    final response = await _supabase
        .from('chat_rooms')
        .select('*, profiles:student_id(name, grade)')
        .order('updated_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> updateRoomStatus(String roomId, String status) async {
    await _supabase.from('chat_rooms').update({'status': status}).eq('id', roomId);
  }
}
