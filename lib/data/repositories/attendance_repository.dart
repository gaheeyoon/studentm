import 'package:supabase_flutter/supabase_flutter.dart';

class AttendanceRepository {
  final _supabase = Supabase.instance.client;

  Future<void> checkIn(String studentId) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    await _supabase.from('attendance').insert({
      'student_id': studentId,
      'date': today.toIso8601String().split('T')[0],
      'status': 'present',
      'check_in_time': now.toIso8601String(),
    });
  }

  Future<Map<String, dynamic>?> getTodayAttendance(String studentId) async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    
    try {
      final response = await _supabase
          .from('attendance')
          .select()
          .eq('student_id', studentId)
          .eq('date', today)
          .maybeSingle();
      return response;
    } catch (e) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getMonthlyAttendance(
      String studentId, int year, int month) async {
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 0);

    final response = await _supabase
        .from('attendance')
        .select()
        .eq('student_id', studentId)
        .gte('date', startDate.toIso8601String().split('T')[0])
        .lte('date', endDate.toIso8601String().split('T')[0]);

    return List<Map<String, dynamic>>.from(response);
  }

  // Admin methods
  Future<List<Map<String, dynamic>>> getDailySummary(DateTime date) async {
    final dateStr = date.toIso8601String().split('T')[0];
    final response = await _supabase
        .from('attendance')
        .select('*, profiles(name, grade)')
        .eq('date', dateStr);
    return List<Map<String, dynamic>>.from(response);
  }
}
