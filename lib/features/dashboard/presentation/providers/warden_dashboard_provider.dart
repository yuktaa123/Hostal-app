import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../providers/auth_provider.dart';

/// Warden dashboard stats provider.
final wardenStatsProvider =
    FutureProvider.autoDispose<Map<String, int>>((ref) async {
  final service = ref.watch(firestoreServiceProvider);

  final roomStatsFuture = service.getRoomStats();
  final complaintsFuture = service.getPendingComplaintsCount();
  final studentsFuture = service.getTotalStudentsCount();

  final results = await Future.wait([roomStatsFuture, complaintsFuture, studentsFuture]);

  final roomStats = results[0] as Map<String, int>;
  final pendingComplaints = results[1] as int;
  final totalStudents = results[2] as int;

  return {
    ...roomStats,
    'pendingComplaints': pendingComplaints,
    'totalStudents': totalStudents,
  };
});
