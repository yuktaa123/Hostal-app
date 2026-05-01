import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/error/app_error.dart';
import '../../../core/router/app_router.dart';
import '../../../providers/auth_provider.dart';

/// Determines the destination route after the splash check.
///
/// Resolution order:
/// 1. No Firebase user              → [AppRoutes.roleSelect]
/// 2. User exists, Firestore error  → sign out → [AppRoutes.roleSelect]
/// 3. role == 'warden'              → [AppRoutes.wardenDashboard]
/// 4. role == 'student' (default)   → [AppRoutes.studentDashboard]
final splashNavigationProvider = FutureProvider.autoDispose<String>((ref) async {
  final auth = FirebaseAuth.instance;
  final user = auth.currentUser;

  if (user == null) return AppRoutes.roleSelect;

  final firestoreService = ref.read(firestoreServiceProvider);

  try {
    final result = await firestoreService.getUser(user.uid);

    if (result.isSuccess) {
      final role = result.data.role;
      if (role == AppConstants.roleWarden) return AppRoutes.wardenDashboard;
      return AppRoutes.studentDashboard;
    }

    // Document missing or DB error → force sign-out
    await auth.signOut();
    return AppRoutes.roleSelect;
  } catch (_) {
    await auth.signOut();
    return AppRoutes.roleSelect;
  }
});
