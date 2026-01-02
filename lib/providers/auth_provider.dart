import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AsyncValue<Session?>>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<AsyncValue<Session?>> {
  AuthNotifier() : super(const AsyncValue.loading()) {
    _init();
  }

  final _supabase = Supabase.instance.client;

  void _init() {
    // Initial session
    final session = _supabase.auth.currentSession;
    state = AsyncValue.data(session);

    // Listen to changes
    _supabase.auth.onAuthStateChange.listen((data) {
      state = AsyncValue.data(data.session);
    });
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
  }
}

final profileProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final session = ref.watch(authProvider).value;
  if (session == null) return null;

  final response = await Supabase.instance.client
      .from('profiles')
      .select()
      .eq('id', session.user.id)
      .single();
  
  return response;
});
