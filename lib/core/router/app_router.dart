import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Auth screens
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/role_select_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/warden_login_screen.dart';

// Student screens
import '../../features/complaints/presentation/complaint_detail_screen.dart';
import '../../features/complaints/presentation/complaints_screen.dart';
import '../../features/complaints/presentation/new_complaint_screen.dart';
import '../../features/dashboard/presentation/student_dashboard_screen.dart';
import '../../features/fees/presentation/fee_detail_screen.dart';
import '../../features/fees/presentation/fees_screen.dart';
import '../../features/leave/presentation/leave_screen.dart';
import '../../features/leave/presentation/new_leave_screen.dart';
import '../../features/mess/presentation/mess_menu_screen.dart';
import '../../features/notices/presentation/notice_detail_screen.dart';
import '../../features/notices/presentation/notices_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/rooms/presentation/book_room_screen.dart';
import '../../features/rooms/presentation/my_room_screen.dart';
import '../../features/rooms/presentation/room_detail_screen.dart';
import '../../features/rooms/presentation/rooms_screen.dart';

// Warden screens
import '../../features/complaints/presentation/warden_complaint_detail_screen.dart';
import '../../features/complaints/presentation/warden_complaints_screen.dart';
import '../../features/dashboard/presentation/warden_dashboard_screen.dart';
import '../../features/dashboard/presentation/warden_reports_screen.dart';
import '../../features/dashboard/presentation/warden_student_detail_screen.dart';
import '../../features/dashboard/presentation/warden_students_screen.dart';
import '../../features/fees/presentation/warden_fee_detail_screen.dart';
import '../../features/fees/presentation/warden_fees_screen.dart';
import '../../features/leave/presentation/warden_leave_screen.dart';
import '../../features/mess/presentation/warden_mess_screen.dart';
import '../../features/notices/presentation/new_notice_screen.dart';
import '../../features/notices/presentation/warden_notices_screen.dart';
import '../../features/profile/presentation/warden_profile_screen.dart';
import '../../features/rooms/presentation/add_room_screen.dart';
import '../../features/rooms/presentation/warden_room_detail_screen.dart';
import '../../features/rooms/presentation/warden_rooms_screen.dart';

// Models
import '../../models/complaint_model.dart';
import '../../models/fee_model.dart';
import '../../models/notice_model.dart';
import '../../models/room_model.dart';
import '../../models/user_model.dart';

// Providers
import '../../providers/auth_provider.dart';

// ─── Route Names ──────────────────────────────────────────────────────────────

class AppRoutes {
  AppRoutes._();

  // Shared
  static const String splash = '/';
  static const String onboarding = '/onboarding';

  // Auth
  static const String roleSelect = '/role-select';
  static const String studentLogin = '/student/login';
  static const String studentRegister = '/student/register';
  static const String wardenLogin = '/warden/login';
  static const String forgotPassword = '/forgot-password';

  // Student shell
  static const String studentShell = '/student';
  static const String studentDashboard = '/student/dashboard';
  static const String studentRooms = '/student/rooms';
  static const String studentRoomDetail = '/student/rooms/:roomId';
  static const String studentBookRoom = '/student/rooms/:roomId/book';
  static const String studentMyRoom = '/student/my-room';
  static const String studentFees = '/student/fees';
  static const String studentFeeDetail = '/student/fees/:feeId';
  static const String studentComplaints = '/student/complaints';
  static const String studentComplaintDetail = '/student/complaints/:complaintId';
  static const String studentNewComplaint = '/student/complaints/new';
  static const String studentNotices = '/student/notices';
  static const String studentNoticeDetail = '/student/notices/:noticeId';
  static const String studentLeave = '/student/leave';
  static const String studentNewLeave = '/student/leave/new';
  static const String studentMess = '/student/mess';
  static const String studentProfile = '/student/profile';
  static const String studentEditProfile = '/student/profile/edit';

  // Warden shell
  static const String wardenShell = '/warden';
  static const String wardenDashboard = '/warden/dashboard';
  static const String wardenStudents = '/warden/students';
  static const String wardenStudentDetail = '/warden/students/:studentId';
  static const String wardenRooms = '/warden/rooms';
  static const String wardenRoomDetail = '/warden/rooms/:roomId';
  static const String wardenAddRoom = '/warden/rooms/add';
  static const String wardenFees = '/warden/fees';
  static const String wardenFeeDetail = '/warden/fees/:feeId';
  static const String wardenComplaints = '/warden/complaints';
  static const String wardenComplaintDetail = '/warden/complaints/:complaintId';
  static const String wardenNotices = '/warden/notices';
  static const String wardenNewNotice = '/warden/notices/new';
  static const String wardenLeave = '/warden/leave';
  static const String wardenMess = '/warden/mess';
  static const String wardenReports = '/warden/reports';
  static const String wardenProfile = '/warden/profile';
}

// ─── Router Provider ──────────────────────────────────────────────────────────

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      return authState.when(
        data: (user) {
          final isOnSplash = state.matchedLocation == AppRoutes.splash;
          final isOnOnboarding = state.matchedLocation == AppRoutes.onboarding;
          // All screens that unauthenticated users are allowed to visit.
          final isOnAuth = state.matchedLocation.startsWith('/student/login') ||
              state.matchedLocation.startsWith('/student/register') ||
              state.matchedLocation.startsWith('/warden/login') ||
              state.matchedLocation == AppRoutes.roleSelect ||
              state.matchedLocation == AppRoutes.forgotPassword;

          // Not authenticated — allow auth/onboarding screens to stay,
          // but redirect everything else (including splash) to role-select.
          if (user == null) {
            if (isOnOnboarding || isOnAuth) return null;
            return AppRoutes.roleSelect;
          }

          // Authenticated — check role for cross-access protection
          final role = ref.read(currentUserRoleProvider);
          if (role == null) return null; // Still loading role

          if (role == 'student') {
            if (state.matchedLocation.startsWith('/warden')) {
              return AppRoutes.studentDashboard;
            }
            if (isOnAuth || isOnSplash) return AppRoutes.studentDashboard;
          }

          if (role == 'warden') {
            if (state.matchedLocation.startsWith('/student')) {
              return AppRoutes.wardenDashboard;
            }
            if (isOnAuth || isOnSplash) return AppRoutes.wardenDashboard;
          }

          return null;
        },
        loading: () => null,
        error: (_, __) => AppRoutes.roleSelect,
      );
    },
    routes: [
      // ─── Splash ────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (_, __) => const SplashScreen(),
      ),

      // ─── Onboarding ────────────────────────────────────────
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (_, __) => const _OnboardingPlaceholder(),
      ),

      // ─── Auth ──────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.roleSelect,
        name: 'roleSelect',
        builder: (_, __) => const RoleSelectScreen(),
      ),
      GoRoute(
        path: AppRoutes.studentLogin,
        name: 'studentLogin',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.studentRegister,
        name: 'studentRegister',
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.wardenLogin,
        name: 'wardenLogin',
        builder: (_, __) => const WardenLoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgotPassword',
        builder: (_, __) => const ForgotPasswordScreen(),
      ),

      // ─── Student Routes ────────────────────────────────────
      GoRoute(
        path: AppRoutes.studentDashboard,
        name: 'studentDashboard',
        builder: (_, __) => const StudentDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.studentRooms,
        name: 'studentRooms',
        builder: (_, __) => const RoomsScreen(),
        routes: [
          GoRoute(
            path: ':roomId',
            name: 'studentRoomDetail',
            builder: (_, state) {
              final room = state.extra as RoomModel;
              return RoomDetailScreen(room: room);
            },
            routes: [
              GoRoute(
                path: 'book',
                name: 'studentBookRoom',
                builder: (_, state) {
                  final room = state.extra as RoomModel;
                  return BookRoomScreen(room: room);
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.studentMyRoom,
        name: 'studentMyRoom',
        builder: (_, __) => const MyRoomScreen(),
      ),
      GoRoute(
        path: AppRoutes.studentFees,
        name: 'studentFees',
        builder: (_, __) => const FeesScreen(),
        routes: [
          GoRoute(
            path: ':feeId',
            name: 'studentFeeDetail',
            builder: (_, state) {
              final fee = state.extra as FeeModel;
              return FeeDetailScreen(fee: fee);
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.studentComplaints,
        name: 'studentComplaints',
        builder: (_, __) => const ComplaintsScreen(),
        routes: [
          GoRoute(
            path: 'new',
            name: 'studentNewComplaint',
            builder: (_, __) => const NewComplaintScreen(),
          ),
          GoRoute(
            path: ':complaintId',
            name: 'studentComplaintDetail',
            builder: (_, state) {
              final complaint = state.extra as ComplaintModel;
              return ComplaintDetailScreen(complaint: complaint);
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.studentNotices,
        name: 'studentNotices',
        builder: (_, __) => const NoticesScreen(),
        routes: [
          GoRoute(
            path: ':noticeId',
            name: 'studentNoticeDetail',
            builder: (_, state) {
              final notice = state.extra as NoticeModel;
              return NoticeDetailScreen(notice: notice);
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.studentLeave,
        name: 'studentLeave',
        builder: (_, __) => const LeaveScreen(),
        routes: [
          GoRoute(
            path: 'new',
            name: 'studentNewLeave',
            builder: (_, __) => const NewLeaveScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.studentMess,
        name: 'studentMess',
        builder: (_, __) => const MessMenuScreen(),
      ),
      GoRoute(
        path: AppRoutes.studentProfile,
        name: 'studentProfile',
        builder: (_, __) => const ProfileScreen(),
        routes: [
          GoRoute(
            path: 'edit',
            name: 'studentEditProfile',
            builder: (_, __) => const EditProfileScreen(),
          ),
        ],
      ),

      // ─── Warden Routes ─────────────────────────────────────
      GoRoute(
        path: AppRoutes.wardenDashboard,
        name: 'wardenDashboard',
        builder: (_, __) => const WardenDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.wardenStudents,
        name: 'wardenStudents',
        builder: (_, __) => const WardenStudentsScreen(),
        routes: [
          GoRoute(
            path: ':studentId',
            name: 'wardenStudentDetail',
            builder: (_, state) {
              final student = state.extra as UserModel;
              return WardenStudentDetailScreen(student: student);
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.wardenRooms,
        name: 'wardenRooms',
        builder: (_, __) => const WardenRoomsScreen(),
        routes: [
          GoRoute(
            path: 'add',
            name: 'wardenAddRoom',
            builder: (_, __) => const AddRoomScreen(),
          ),
          GoRoute(
            path: ':roomId',
            name: 'wardenRoomDetail',
            builder: (_, state) {
              final room = state.extra as RoomModel;
              return WardenRoomDetailScreen(room: room);
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.wardenFees,
        name: 'wardenFees',
        builder: (_, __) => const WardenFeesScreen(),
        routes: [
          GoRoute(
            path: ':feeId',
            name: 'wardenFeeDetail',
            builder: (_, state) {
              final fee = state.extra as FeeModel;
              return WardenFeeDetailScreen(fee: fee);
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.wardenComplaints,
        name: 'wardenComplaints',
        builder: (_, __) => const WardenComplaintsScreen(),
        routes: [
          GoRoute(
            path: ':complaintId',
            name: 'wardenComplaintDetail',
            builder: (_, state) {
              final complaint = state.extra as ComplaintModel;
              return WardenComplaintDetailScreen(complaint: complaint);
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.wardenNotices,
        name: 'wardenNotices',
        builder: (_, __) => const WardenNoticesScreen(),
        routes: [
          GoRoute(
            path: 'new',
            name: 'wardenNewNotice',
            builder: (_, __) => const NewNoticeScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.wardenLeave,
        name: 'wardenLeave',
        builder: (_, __) => const WardenLeaveScreen(),
      ),
      GoRoute(
        path: AppRoutes.wardenMess,
        name: 'wardenMess',
        builder: (_, __) => const WardenMessScreen(),
      ),
      GoRoute(
        path: AppRoutes.wardenReports,
        name: 'wardenReports',
        builder: (_, __) => const WardenReportsScreen(),
      ),
      GoRoute(
        path: AppRoutes.wardenProfile,
        name: 'wardenProfile',
        builder: (_, __) => const WardenProfileScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.error}'),
      ),
    ),
  );
});

// ─── Placeholder Screens ─────────────────────────────────────────────────────
// Only the onboarding placeholder remains — all other screens are implemented.

class _OnboardingPlaceholder extends StatelessWidget {
  const _OnboardingPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Onboarding')),
    );
  }
}
