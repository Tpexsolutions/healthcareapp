// ApiEndpoints contains all backend route paths used by the Flutter app.
 //
 // baseUrl is the server address (defaults to localhost for development).
 // In production you can build with a different API_BASE_URL.
 class ApiEndpoints {
  // Base URL of the backend server.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5000',
  );
  // For Android emulator, use: http://10.0.2.2:3000
  // For iOS simulator, use: http://localhost:3000
  // For physical device, use your computer's IP: http://192.168.x.x:3000

  // Auth endpoints (OTP login)
  static const String login = '/auth/login';
  static const String verifyOtp = '/auth/verify-otp';

  // Patient endpoints
  static const String patientRegister = '/patients/register';
  static const String patientMe = '/patients/me';

  // Doctor endpoints
  static const String doctors = '/doctors';
  static const String doctorRegister = '/doctors/register';
  static const String doctorMe = '/doctors/me';
  static const String doctorOnlineStatus = '/doctors/me/online-status';
  static const String doctorRegistrationCertificate = '/doctors/me/registration-certificate';
  static const String doctorIdentityDocs = '/doctors/me/identity-docs';

  // Admin endpoints
  static const String adminPendingDoctors = '/admin/doctors/pending';
  static const String adminVerifiedDoctors = '/admin/doctors/verified';
  static const String adminRegisterDoctor = '/admin/doctors/register';
  /// adminDoctorDetails.
  static String adminDoctorDetails(String doctorId) => '/admin/doctors/$doctorId';
  /// adminDoctorProfilePhoto.
  static String adminDoctorProfilePhoto(String doctorId) => '/admin/doctors/$doctorId/profile-photo';
  /// adminApproveDoctor.
  static String adminApproveDoctor(String doctorId) => '/admin/doctors/$doctorId/approve';
  static const String adminAddAdmin = '/admin/admins';

  // Admin: patients
  static const String adminPatients = '/admin/patients';
  /// adminPatientDetails.
  static String adminPatientDetails(String patientId) => '/admin/patients/$patientId';
  /// adminPatientProfilePhoto.
  static String adminPatientProfilePhoto(String patientId) => '/admin/patients/$patientId/profile-photo';

  // Admin: appointments
  static const String adminAppointmentDoctors = '/admin/appointments/doctors';
  /// adminDoctorAppointments.
  static String adminDoctorAppointments(String doctorId) => '/admin/appointments/doctors/$doctorId';

  // Files (download by fileId)
  static String fileById(String fileId) => '/files/$fileId';

  // Appointment endpoints
  static const String appointments = '/appointments';
  static const String appointmentAvailableSlots = '/appointments/available-slots';
  static const String myAppointments = '/appointments/me';
  static const String myDoctorAppointments = '/appointments/doctor/me';
  static const String myDoctorPatients = '/appointments/doctor/patients';
  /// myDoctorPatientHistory.
  static String myDoctorPatientHistory(String patientId) => '/appointments/doctor/patients/$patientId';
  /// myDoctorPatientProfilePhoto.
  static String myDoctorPatientProfilePhoto(String patientId) => '/appointments/doctor/patients/$patientId/profile-photo';
  /// cancelAppointment.
  static String cancelAppointment(String appointmentId) => '/appointments/$appointmentId/cancel';
  /// rescheduleAppointment.
  static String rescheduleAppointment(String appointmentId) => '/appointments/$appointmentId/reschedule';

  // Chat endpoints
  static const String chatsMe = '/chats/me';
  static const String chatsConversation = '/chats/conversation';
  static String chatMessages(String conversationId) => '/chats/$conversationId/messages';
}
