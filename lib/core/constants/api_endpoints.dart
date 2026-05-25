// ApiEndpoints contains all backend route paths used by the Flutter app.
 //
 // baseUrl is the server address (defaults to localhost for development).
 // In production you can build with a different API_BASE_URL.
 import 'package:flutter/foundation.dart';
 
 class ApiEndpoints {
  // Base URL of the backend server.
  // Production: https://backendofmedicalapp11.onrender.com/
  // Development (Android emulator): http://10.0.2.2:5000
  // Development (iOS simulator): http://localhost:5000
  static String get _defaultBaseUrl {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }

    return 'http://localhost:5000';
  }

  static String get baseUrl {
    const envBaseUrl = String.fromEnvironment('API_BASE_URL');
    const envBaseUrlWeb = String.fromEnvironment('API_BASE_URL_WEB');
    const envBaseUrlAndroid = String.fromEnvironment('API_BASE_URL_ANDROID');
    const envBaseUrlIos = String.fromEnvironment('API_BASE_URL_IOS');

    String? selected;
    if (kIsWeb) {
      selected = envBaseUrlWeb.trim().isNotEmpty ? envBaseUrlWeb : envBaseUrl;
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      selected = envBaseUrlAndroid.trim().isNotEmpty ? envBaseUrlAndroid : envBaseUrl;
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      selected = envBaseUrlIos.trim().isNotEmpty ? envBaseUrlIos : envBaseUrl;
    } else {
      selected = envBaseUrl;
    }

    if (selected.trim().isNotEmpty) return selected.trim();
    return _defaultBaseUrl;
  }
  // Production server: https://backendofmedicalapp11.onrender.com/
  // For physical device (local dev), use your computer's IP: http://192.168.x.x:5000
  // For Android emulator, use: http://10.0.2.2:5000
  // For iOS simulator, use: http://localhost:5000

  // Auth endpoints (OTP login)
  static const String login = '/auth/login';
  // OTP REMOVED:
  // static const String verifyOtp = '/auth/verify-otp';

  // Patient endpoints
  static const String patientRegister = '/patients/register';
  static const String patientMe = '/patients/me';

  // Doctor endpoints
  static const String doctors = '/doctors';
  static const String doctorRegister = '/doctors/register';
  static const String doctorMe = '/doctors/me';
  static const String doctorOnlineStatus = '/doctors/me/online-status';
  static const String doctorConsultationFee = '/doctors/me/consultation-fee';
  static const String doctorRegistrationCertificate = '/doctors/me/registration-certificate';
  static const String doctorIdentityDocs = '/doctors/me/identity-docs';
  static String doctorRating(String doctorId) => '/doctors/$doctorId/rating';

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
  /// adminDoctorRating.
  static String adminDoctorRating(String doctorId) => '/admin/doctors/$doctorId/rating';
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
  /// appointmentById.
  static String appointmentById(String appointmentId) => '/appointments/$appointmentId';
  /// myDoctorPatientHistory.
  static String myDoctorPatientHistory(String patientId) => '/appointments/doctor/patients/$patientId';
  /// myDoctorPatientProfilePhoto.
  static String myDoctorPatientProfilePhoto(String patientId) => '/appointments/doctor/patients/$patientId/profile-photo';
  /// cancelAppointment.
  static String cancelAppointment(String appointmentId) => '/appointments/$appointmentId/cancel';
  /// rescheduleAppointment.
  static String rescheduleAppointment(String appointmentId) => '/appointments/$appointmentId/reschedule';

  static const String chatsMe = '/chats/me';
  static const String chatsConversation = '/chats/conversation';
  static String chatMessages(String conversationId) => '/chats/$conversationId/messages';
  static String chatMessageAck(String conversationId, String messageId) =>
      '/chats/$conversationId/messages/$messageId/ack';

  static const String e2eeMyBundle = '/e2ee/me/bundle';
  static String e2eePeerBundle(String role, String profileId) => '/e2ee/bundles/$role/$profileId';

  // Payment endpoints
  static String paymentCreateOrderForAppointment(String appointmentId) =>
      '/payments/appointments/$appointmentId/order';
  static String paymentVerifyForAppointment(String appointmentId) =>
      '/payments/appointments/$appointmentId/verify';
  static String paymentFailForAppointment(String appointmentId) =>
      '/payments/appointments/$appointmentId/fail';

  // Referral endpoints
  static const String referrals = '/referrals';
  static const String myPendingReferral = '/referrals/me/pending';
  static String respondToReferral(String referralId) => '/referrals/$referralId/respond';
}
