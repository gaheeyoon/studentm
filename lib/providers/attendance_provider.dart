import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studentm/data/repositories/attendance_repository.dart';
import 'package:studentm/providers/auth_provider.dart';

final attendanceRepositoryProvider = Provider((ref) => AttendanceRepository());

final todayAttendanceProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final session = ref.watch(authProvider).value;
  if (session == null) return null;
  
  return ref.read(attendanceRepositoryProvider).getTodayAttendance(session.user.id);
});

final checkInControllerProvider = StateNotifierProvider<CheckInController, AsyncValue<void>>((ref) {
  return CheckInController(ref);
});

class CheckInController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  CheckInController(this._ref) : super(const AsyncValue.data(null));

  Future<void> checkIn() async {
    final session = _ref.read(authProvider).value;
    if (session == null) return;

    state = const AsyncValue.loading();
    try {
      await _ref.read(attendanceRepositoryProvider).checkIn(session.user.id);
      _ref.invalidate(todayAttendanceProvider);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
