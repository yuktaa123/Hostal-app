/// App-wide constants for HostelEase.
class AppConstants {
  AppConstants._();

  // ─── App Info ─────────────────────────────────────────────
  static const String appName = 'HostelEase';
  static const String appVersion = '1.0.0';
  static const String appPackageName = 'com.hostelease.app';

  // ─── Firestore Collection Names ───────────────────────────
  static const String usersCollection = 'users';
  static const String roomsCollection = 'rooms';
  static const String bookingsCollection = 'bookings';
  static const String feesCollection = 'fees';
  static const String complaintsCollection = 'complaints';
  static const String noticesCollection = 'notices';
  static const String leaveRequestsCollection = 'leaveRequests';
  static const String messMenuCollection = 'messMenu';

  // ─── User Roles ───────────────────────────────────────────
  static const String roleStudent = 'student';
  static const String roleWarden = 'warden';
  static const String roleSuperAdmin = 'superadmin';

  // ─── Registration Statuses ────────────────────────────────
  static const String statusPending = 'pending';
  static const String statusApproved = 'approved';
  static const String statusRejected = 'rejected';

  // ─── Room Statuses ────────────────────────────────────────
  static const String roomStatusVacant = 'vacant';
  static const String roomStatusOccupied = 'occupied';
  static const String roomStatusMaintenance = 'maintenance';

  // ─── Room Types ───────────────────────────────────────────
  static const String roomTypeSingle = 'single';
  static const String roomTypeDouble = 'double';
  static const String roomTypeTriple = 'triple';

  // ─── Complaint Categories ─────────────────────────────────
  static const String complaintElectrical = 'Electrical';
  static const String complaintPlumbing = 'Plumbing';
  static const String complaintCleanliness = 'Cleanliness';
  static const String complaintOther = 'Other';

  static const List<String> complaintCategories = [
    complaintElectrical,
    complaintPlumbing,
    complaintCleanliness,
    complaintOther,
  ];

  // ─── Complaint Statuses ───────────────────────────────────
  static const String complaintPending = 'Pending';
  static const String complaintInProgress = 'In Progress';
  static const String complaintResolved = 'Resolved';

  // ─── Notice Categories ────────────────────────────────────
  static const String noticeGeneral = 'General';
  static const String noticeUrgent = 'Urgent';
  static const String noticeEvents = 'Events';

  static const List<String> noticeCategories = [
    noticeGeneral,
    noticeUrgent,
    noticeEvents,
  ];

  // ─── Leave Request Statuses ───────────────────────────────
  static const String leavePending = 'pending';
  static const String leaveApproved = 'approved';
  static const String leaveRejected = 'rejected';

  // ─── Fee Statuses ─────────────────────────────────────────
  static const String feePaid = 'paid';
  static const String feeUnpaid = 'unpaid';
  static const String feePartial = 'partial';

  // ─── Booking Statuses ─────────────────────────────────────
  static const String bookingPending = 'pending';
  static const String bookingConfirmed = 'confirmed';
  static const String bookingCheckedIn = 'checked_in';
  static const String bookingCheckedOut = 'checked_out';
  static const String bookingCancelled = 'cancelled';

  // ─── Days of the Week ─────────────────────────────────────
  static const List<String> daysOfWeek = [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday',
  ];

  // ─── Meal Types ───────────────────────────────────────────
  static const List<String> mealTypes = ['breakfast', 'lunch', 'dinner'];

  // ─── Amenities ────────────────────────────────────────────
  static const List<String> roomAmenities = [
    'AC',
    'Wi-Fi',
    'Attached Bathroom',
    'Study Table',
    'Wardrobe',
    'Balcony',
    'TV',
    'Refrigerator',
  ];

  // ─── Pagination ───────────────────────────────────────────
  static const int pageSize = 20;

  // ─── SharedPreferences Keys ───────────────────────────────
  static const String prefOnboardingDone = 'onboarding_done';
  static const String prefThemeMode = 'theme_mode';
  static const String prefFcmToken = 'fcm_token';

  // ─── Firebase Storage Paths ───────────────────────────────
  static const String storageProfilePics = 'profile_pictures';
  static const String storageComplaints = 'complaints';
  static const String storageRooms = 'rooms';
  static const String storageNotices = 'notices';
  static const String storageIdProofs = 'id_proofs';

  // ─── Animation Durations ─────────────────────────────────
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationMedium = Duration(milliseconds: 350);
  static const Duration animationSlow = Duration(milliseconds: 600);

  // ─── Razorpay (Test Mode) ─────────────────────────────────
  static const String razorpayKeyId = 'rzp_test_YOUR_KEY_HERE';

  // ─── Notification Channel ────────────────────────────────
  static const String notifChannelId = 'hostelease_notifications';
  static const String notifChannelName = 'HostelEase Notifications';
  static const String notifChannelDesc = 'Hostel alerts, fee reminders, and updates';
}
