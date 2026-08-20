import '../models/user_model.dart';

abstract class AuthRepository {
  Future<UserModel> login({required String email, required String password});
  Future<UserModel> register({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
    String? hospital,
    String? relationshipToPatient,
    String? diagnosis,
  });
  Future<UserModel?> checkAuthStatus();
  Future<void> logout();
}

class FakeAuthRepository implements AuthRepository {
  UserModel? _currentUser;

  @override
  Future<UserModel> login({required String email, required String password}) async {
    await Future.delayed(const Duration(milliseconds: 600));
    UserRole role = UserRole.patient;
    if (email.contains('therapist')) role = UserRole.therapist;
    if (email.contains('caregiver')) role = UserRole.caregiver;

    _currentUser = UserModel(
      id: 'mock-uuid-1234',
      email: email,
      fullName: 'John Doe',
      role: role,
    );
    return _currentUser!;
  }

  @override
  Future<UserModel> register({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
    String? hospital,
    String? relationshipToPatient,
    String? diagnosis,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));
    _currentUser = UserModel(
      id: 'mock-uuid-5678',
      email: email,
      fullName: fullName,
      role: role,
    );
    return _currentUser!;
  }

  @override
  Future<UserModel?> checkAuthStatus() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _currentUser;
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _currentUser = null;
  }
}
