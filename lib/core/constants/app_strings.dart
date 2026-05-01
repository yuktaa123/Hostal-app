/// All user-facing strings in one place for easy localisation later.
class AppStrings {
  AppStrings._();

  // ─── App ─────────────────────────────────────────────────
  static const String appName = 'HostelEase';
  static const String appTagline = 'Your home away from home';

  // ─── Onboarding ──────────────────────────────────────────
  static const String onboarding1Title = 'Smart Room Booking';
  static const String onboarding1Subtitle =
      'Browse available rooms, check amenities, and book your perfect stay in seconds.';

  static const String onboarding2Title = 'Track Everything';
  static const String onboarding2Subtitle =
      'Monitor your fees, raise complaints, and stay updated with hostel notices — all in one app.';

  static const String onboarding3Title = 'Stay Connected';
  static const String onboarding3Subtitle =
      'Get instant push notifications for fee reminders, complaint updates, and urgent announcements.';

  static const String getStarted = 'Get Started';
  static const String next = 'Next';
  static const String skip = 'Skip';

  // ─── Auth ────────────────────────────────────────────────
  static const String login = 'Login';
  static const String register = 'Register';
  static const String logout = 'Logout';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String forgotPassword = 'Forgot Password?';
  static const String sendResetLink = 'Send Reset Link';
  static const String orContinueWith = 'Or continue with';
  static const String signInWithGoogle = 'Sign in with Google';
  static const String dontHaveAccount = "Don't have an account? ";
  static const String alreadyHaveAccount = 'Already have an account? ';
  static const String studentLogin = 'Student Login';
  static const String wardenLogin = 'Staff / Warden Login';

  // ─── Registration ────────────────────────────────────────
  static const String fullName = 'Full Name';
  static const String phone = 'Phone Number';
  static const String roomPreference = 'Room Preference';
  static const String uploadIdProof = 'Upload ID Proof';
  static const String registrationPending =
      'Your registration is pending approval by the warden.';

  // ─── Dashboard ───────────────────────────────────────────
  static const String dashboard = 'Dashboard';
  static const String welcome = 'Welcome back';
  static const String feeDueDate = 'Fee Due Date';
  static const String pendingComplaints = 'Pending Complaints';
  static const String upcomingNotices = 'Latest Notice';
  static const String quickActions = 'Quick Actions';

  // ─── Rooms ───────────────────────────────────────────────
  static const String rooms = 'Rooms';
  static const String availableRooms = 'Available Rooms';
  static const String roomDetails = 'Room Details';
  static const String bookRoom = 'Book This Room';
  static const String myRoom = 'My Room';
  static const String roomChange = 'Request Room Change';
  static const String roommates = 'Roommates';
  static const String floor = 'Floor';
  static const String capacity = 'Capacity';
  static const String pricePerMonth = 'Price / Month';

  // ─── Fees ────────────────────────────────────────────────
  static const String fees = 'Fees';
  static const String feeBreakdown = 'Fee Breakdown';
  static const String payFee = 'Pay Fee';
  static const String paymentHistory = 'Payment History';
  static const String downloadReceipt = 'Download Receipt';
  static const String rent = 'Rent';
  static const String mess = 'Mess';
  static const String electricity = 'Electricity';
  static const String maintenance = 'Maintenance';
  static const String totalAmount = 'Total Amount';
  static const String paidAmount = 'Paid';
  static const String dueAmount = 'Due';
  static const String dueDate = 'Due Date';

  // ─── Complaints ──────────────────────────────────────────
  static const String complaints = 'Complaints';
  static const String raiseComplaint = 'Raise a Complaint';
  static const String complaintCategory = 'Category';
  static const String complaintDescription = 'Describe the Issue';
  static const String uploadPhoto = 'Upload Photo';
  static const String submitComplaint = 'Submit Complaint';
  static const String complaintStatus = 'Status';

  // ─── Notices ─────────────────────────────────────────────
  static const String notices = 'Notice Board';
  static const String postNotice = 'Post Notice';
  static const String noticeTitle = 'Notice Title';
  static const String noticeDescription = 'Description';
  static const String noticeCategory = 'Category';
  static const String markAsUrgent = 'Mark as Urgent';

  // ─── Leave ───────────────────────────────────────────────
  static const String leave = 'Leave / Outing';
  static const String applyLeave = 'Apply for Leave';
  static const String fromDate = 'From Date';
  static const String toDate = 'To Date';
  static const String reason = 'Reason';
  static const String leaveHistory = 'Leave History';

  // ─── Mess Menu ───────────────────────────────────────────
  static const String messMenu = 'Mess Menu';
  static const String weeklyMenu = 'Weekly Menu';
  static const String breakfast = 'Breakfast';
  static const String lunch = 'Lunch';
  static const String dinner = 'Dinner';
  static const String rateMeal = 'Rate Today\'s Meal';

  // ─── Profile ─────────────────────────────────────────────
  static const String profile = 'Profile';
  static const String editProfile = 'Edit Profile';
  static const String changePassword = 'Change Password';
  static const String emergencyContact = 'Emergency Contact';
  static const String saveChanges = 'Save Changes';

  // ─── Warden ──────────────────────────────────────────────
  static const String wardenDashboard = 'Warden Dashboard';
  static const String studentManagement = 'Student Management';
  static const String roomManagement = 'Room Management';
  static const String reports = 'Reports & Analytics';
  static const String pendingApprovals = 'Pending Approvals';
  static const String totalStudents = 'Total Students';
  static const String occupiedRooms = 'Occupied';
  static const String vacantRooms = 'Vacant';
  static const String totalRooms = 'Total Rooms';

  // ─── Actions ─────────────────────────────────────────────
  static const String approve = 'Approve';
  static const String reject = 'Reject';
  static const String cancel = 'Cancel';
  static const String save = 'Save';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String add = 'Add';
  static const String search = 'Search';
  static const String filter = 'Filter';
  static const String refresh = 'Refresh';
  static const String retry = 'Retry';
  static const String submit = 'Submit';
  static const String confirm = 'Confirm';
  static const String assign = 'Assign';

  // ─── Error / Empty States ─────────────────────────────────
  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String errorNoInternet = 'No internet connection. Check your network.';
  static const String errorUnauthorised = 'You are not authorised to view this.';
  static const String errorNotFound = 'The requested resource was not found.';
  static const String errorTimeout = 'Request timed out. Please try again.';

  static const String emptyComplaints = 'No complaints raised yet.';
  static const String emptyNotices = 'No notices posted yet.';
  static const String emptyRooms = 'No rooms available with these filters.';
  static const String emptyLeave = 'No leave requests found.';
  static const String emptyFees = 'No fee records found.';
  static const String emptyStudents = 'No students registered yet.';

  // ─── Validation ──────────────────────────────────────────
  static const String validationRequired = 'This field is required.';
  static const String validationEmail = 'Please enter a valid email address.';
  static const String validationPhone = 'Please enter a valid 10-digit phone number.';
  static const String validationPasswordMin = 'Password must be at least 8 characters.';
  static const String validationPasswordMatch = 'Passwords do not match.';
  static const String validationName = 'Name must be at least 2 characters.';
}
