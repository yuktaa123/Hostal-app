import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/auth_provider.dart';
import '../../domain/dashboard_data.dart';

/// Single source of truth for all Student Dashboard data.
///
/// Delegates aggregation to [FirestoreService.getDashboardData], which
/// combines user, fees, complaints, and notices into one stream.
///
/// Throws if the Firebase user is null — the router/splash guard handles
/// redirect to the role-select screen before this screen is ever shown.
final dashboardProvider =
    StreamProvider.autoDispose<DashboardData>((ref) {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    throw Exception('User not authenticated');
  }

  return ref.read(firestoreServiceProvider).getDashboardData(user.uid);
});
