import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/app_user.dart';
import '../../presentation/widgets/role_selector.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthRepositoryImpl();

  @override
  Future<AppUser?> signIn(String email, String password, UserRole role) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);

    if (credential.user != null) {
      final doc = await _firestore.collection('users').doc(credential.user!.uid).get();

      if (doc.exists && doc.data() != null) {
        final user = AppUser.fromMap(doc.data()!, doc.id);
        
        if (user.role != role) {
          await _firebaseAuth.signOut();
          throw Exception("Account does not have ${role.name} privileges.");
        }
        return user;
      } else {
        await _firebaseAuth.signOut();
        throw Exception("User record not found in database.");
      }
    }
    return null;
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  @override
  Stream<AppUser?> get onAuthStateChanged => _firebaseAuth.authStateChanges().asyncMap((user) async {
    if (user == null) return null;
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(doc.data()!, doc.id);
  });

  @override
  Future<AppUser?> signUp(String email, String password, String name, UserRole role, {String? specialty}) async {
    if (role == UserRole.admin) {
      final adminQuery = await _firestore.collection('users').where('role', isEqualTo: 'admin').get();
      if (adminQuery.docs.isNotEmpty) {
        throw Exception("An administrator already exists. Only one admin account is permitted.");
      }
    }

    final credential = await _firebaseAuth.createUserWithEmailAndPassword(email: email, password: password);
    
    final newUser = AppUser(
      uid: credential.user!.uid,
      email: email,
      name: _capitalizeName(name),
      role: role,
      specialty: specialty,
    );

    await _firestore.collection('users').doc(newUser.uid).set(newUser.toMap());

    return newUser;
  }

  // Add this inside AuthRepositoryImpl
  Future<AppUser?> verifyPhoneAndLogin({
    required String verificationId,
    required String smsCode,
    required UserRole role,
    String? name,
  }) async {
    // 1. Create the credential from the OTP
    PhoneAuthCredential credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );

    // 2. Sign in to Firebase Auth
    final userCred = await _firebaseAuth.signInWithCredential(credential);

    if (userCred.user != null) {
      // 3. Check if this user already has a Firestore profile
      final doc = await _firestore.collection('users').doc(userCred.user!.uid).get();

      if (!doc.exists) {
        // First time logging in with this phone number - Create the profile!
        final newUser = AppUser(
          uid: userCred.user!.uid,
          email: userCred.user!.phoneNumber ?? 'No Email', // Store phone in the email field or add a phone field to AppUser
          name: _capitalizeName(name != null && name.isNotEmpty ? name : 'Phone User'),
          role: role,
        );

        await _firestore.collection('users').doc(newUser.uid).set(newUser.toMap());
        return newUser;
      } else {
        // Returning user - Validate their role
        final user = AppUser.fromMap(doc.data()!, doc.id);
        
        if (user.role != role) {
          await _firebaseAuth.signOut();
          throw Exception("Account does not have ${role.name} privileges.");
        }
        return user;
      }
    }
    return null;
  }

  String _capitalizeName(String name) {
    if (name.isEmpty) return name;
    return name.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }
}