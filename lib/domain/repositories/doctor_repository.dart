/// lib\domain\repositories\doctor_repository.dart
///
/// Auto-generated documentation comments.
import 'package:tpex_healthcare/core/errors/failure.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entities.dart';

import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';

// doctor_repository.dart
//
// DoctorRepository is a domain-layer contract for doctor-related operations.
//
// It covers both:
// - doctor browsing (getDoctors)
// - doctor profile management (qualifications, specializations, timings)
// - availability and dashboard-style data
//
// Implementations live in the data layer.
abstract class DoctorRepository {
  // Get all doctors
  Future<List<DoctorEntity>> getDoctors();
  
  // Doctor Profile
  Future<Either<Failure, DoctorEntity>> getDoctorProfile(int doctorId);
  /// updateDoctorProfile.
  Future<Either<Failure, DoctorEntity>> updateDoctorProfile(int doctorId, Map<String, dynamic> doctorData);
  
  // Doctor Qualifications
  Future<Either<Failure, List<DoctorQualification>>> getDoctorQualifications(int doctorId);
  /// addQualification.
  Future<Either<Failure, DoctorQualification>> addQualification(DoctorQualification qualification);
  /// updateQualification.
  Future<Either<Failure, void>> updateQualification(DoctorQualification qualification);
  /// deleteQualification.
  Future<Either<Failure, void>> deleteQualification(int qualificationId);
  
  // Doctor Specializations
  Future<Either<Failure, List<DoctorSpecialization>>> getDoctorSpecializations(int doctorId);
  /// addSpecialization.
  Future<Either<Failure, DoctorSpecialization>> addSpecialization(DoctorSpecialization specialization);
  /// updateSpecialization.
  Future<Either<Failure, void>> updateSpecialization(DoctorSpecialization specialization);
  /// deleteSpecialization.
  Future<Either<Failure, void>> deleteSpecialization(int specializationId);
  
  // Doctor Timings
  Future<Either<Failure, List<DoctorTiming>>> getDoctorTimings(int doctorId);
  /// updateDoctorTimings.
  Future<Either<Failure, void>> updateDoctorTimings(int doctorId, List<DoctorTiming> timings);
  
  // Doctor Certificates
  Future<Either<Failure, List<DoctorCertificate>>> getDoctorCertificates(int doctorId);
  /// uploadCertificate.
  Future<Either<Failure, DoctorCertificate>> uploadCertificate(DoctorCertificate certificate, String filePath);
  /// deleteCertificate.
  Future<Either<Failure, void>> deleteCertificate(int certificateId);
  
  // Doctor Availability
  Future<Either<Failure, List<DateTime>>> getAvailableSlots(int doctorId, DateTime date);
  /// checkDoctorAvailability.
  Future<Either<Failure, bool>> checkDoctorAvailability(int doctorId, DateTime date, String timeSlot);
  
  // Doctor Search & Filter
  Future<Either<Failure, List<DoctorEntity>>> searchDoctors({
    String? name,
    String? specialization,
    double? minRating,
    double? maxFee,
    String? location,
    bool? isAvailableNow,
  });
  
  // Doctor Reviews & Ratings
  Future<Either<Failure, double>> getDoctorAverageRating(int doctorId);
  
  // Doctor Dashboard
  Future<Either<Failure, Map<String, dynamic>>> getDoctorDashboardData(int doctorId);
}
