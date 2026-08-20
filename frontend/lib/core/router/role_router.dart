import '../../features/auth/data/models/user_model.dart';

/// Role Router utility determining destination shell path based on authenticated user's role.
class RoleRouter {
  static String getInitialRouteForRole(UserRole? role) {
    switch (role) {
      case UserRole.therapist:
        return '/therapist';
      case UserRole.caregiver:
        return '/caregiver';
      case UserRole.patient:
      default:
        return '/patient';
    }
  }
}
