import 'package:doctor_booking_app/features/auth/presentation/widgets/role_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/app_user.dart';
import '../../data/repositories/auth_repository_impl.dart';

// FIX: Removed databaseProvider entirely

final authRepositoryProvider = Provider<AuthRepositoryImpl>((ref){
  // FIX: AuthRepositoryImpl no longer needs a local DB passed to it
  return AuthRepositoryImpl(); 
});

final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.read(authRepositoryProvider).onAuthStateChanged;
});

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AsyncValue<AppUser?>>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider));
});

class AuthNotifier extends StateNotifier<AsyncValue<AppUser?>> {
  final AuthRepositoryImpl _repository;
  AuthNotifier(this._repository) : super(const AsyncValue.data(null));

  Future<void> login(String email, String password, UserRole role) async {
    state = const AsyncLoading();
    try {
      final user = await _repository.signIn(email, password, role);
      state = AsyncValue.data(user);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    try {
      await _repository.signOut();
      state = const AsyncValue.data(null);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> signUp(String email, String password, String name, UserRole role, {String? specialty}) async {
    state = const AsyncLoading();
    try {
      final user = await _repository.signUp(email, password, name, role, specialty: specialty);
      state = AsyncValue.data(user);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      rethrow; 
    }
  }

  // Add this inside AuthNotifier
  Future<void> loginWithPhone({
    required String verificationId,
    required String smsCode,
    required UserRole role,
    String? name,
  }) async {
    state = const AsyncLoading();
    try {
      final user = await _repository.verifyPhoneAndLogin(
        verificationId: verificationId,
        smsCode: smsCode,
        role: role,
        name: name,
      );
      state = AsyncValue.data(user);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}