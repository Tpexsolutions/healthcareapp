/// lib\domain\repositories\user_repository.dart
///
/// Auto-generated documentation comments.
import 'package:tpex_healthcare/core/errors/failure.dart';
import 'package:tpex_healthcare/domain/entities/user_entities.dart';

// user_repository.dart
//
// UserRepository is a domain-layer contract for:
// - authentication (login/logout/password reset/OTP)
// - loading/updating the current user profile
// - registration flows
//
// Implementations typically live in the data layer and call services/APIs.
abstract class UserRepository {
  // Authentication
  Future<Either<Failure, User>> login(String email, String password);
  /// logout.
  Future<Either<Failure, void>> logout();
  /// forgotPassword.
  Future<Either<Failure, void>> forgotPassword(String email);
  /// resetPassword.
  Future<Either<Failure, void>> resetPassword(String token, String newPassword);
  // OTP REMOVED:
  // Future<Either<Failure, void>> verifyOtp(String email, String otp);
  
  // User Management
  Future<Either<Failure, User>> getCurrentUser();
  /// updateProfile.
  Future<Either<Failure, User>> updateProfile(Map<String, dynamic> userData);
  /// updatePassword.
  Future<Either<Failure, void>> updatePassword(String currentPassword, String newPassword);
  
  // User Types
  Future<Either<Failure, Patient>> getPatientProfile(int userId);
  /// getDoctorProfile.
  Future<Either<Failure, Doctor>> getDoctorProfile(int userId);
  
  // Registration
  Future<Either<Failure, User>> registerPatient(Map<String, dynamic> patientData);
  /// registerDoctor.
  Future<Either<Failure, Doctor>> registerDoctor(Map<String, dynamic> doctorData);
  
  // Profile Images
  Future<Either<Failure, String>> uploadProfileImage(String imagePath);
  
  // Check if email/phone exists
  Future<Either<Failure, bool>> checkEmailExists(String email);
  /// checkPhoneExists.
  Future<Either<Failure, bool>> checkPhoneExists(String phone);
}
