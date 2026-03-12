import '../entities/app_user.dart';
import '../../presentation/widgets/role_selector.dart';

abstract class AuthRepository {
  Future<AppUser?> signIn(String email, String password, UserRole role);
  Future<AppUser?> signUp(
    String email,
    String password,
    String name,
    UserRole role, {
    String? specialty,
  });
  Future<void> signOut();
  Stream<AppUser?> get onAuthStateChanged;
}
