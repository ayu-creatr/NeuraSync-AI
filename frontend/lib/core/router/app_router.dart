import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/patient/patient_shell.dart';
import '../../features/therapist/therapist_shell.dart';
import '../../features/caregiver/caregiver_shell.dart';
import 'role_router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isAuthenticating = authState.status == AuthStatus.initial || authState.status == AuthStatus.authenticating;
      final isAuthenticated = authState.status == AuthStatus.authenticated;
      final isAuthRoute = state.matchedLocation == '/login' || state.matchedLocation == '/register';
      final isSplash = state.matchedLocation == '/';

      // Let the splash screen handle its own navigation
      if (isSplash) return null;

      if (isAuthenticating) return null;

      if (!isAuthenticated && !isAuthRoute) {
        return '/login';
      }

      if (isAuthenticated && isAuthRoute) {
        return RoleRouter.getInitialRouteForRole(authState.user?.role);
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/patient',
        builder: (context, state) => const PatientShell(),
      ),
      GoRoute(
        path: '/therapist',
        builder: (context, state) => const TherapistShell(),
      ),
      GoRoute(
        path: '/caregiver',
        builder: (context, state) => const CaregiverShell(),
      ),
    ],
  );
});
