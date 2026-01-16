// doctor_repository_impl.dart
// - Doctor repository implementation
// - Data source coordination
// - Repository interface implementation
//
// DoctorRepositoryImpl is the data-layer implementation of DoctorRepository.
//
// Current behavior in this project:
// - getDoctors() loads doctors from a bundled JSON file in assets
// - results are cached in memory to avoid re-reading the asset
//
// Other methods are present to match a more complete DoctorRepository
// interface, but are currently not implemented.
import 'package:tpex_healthcare/core/utils/helpers.dart';
import 'package:tpex_healthcare/core/errors/failure.dart';
import 'package:tpex_healthcare/data/models/doctor_model.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entities.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';
import 'package:tpex_healthcare/domain/repositories/doctor_repository.dart';

/// DoctorRepositoryImpl.
class DoctorRepositoryImpl implements DoctorRepository {
  static const String _doctorsJsonPath = 'assets/data/doctors.json';
  // Simple in-memory cache for the loaded doctors list.
  List<DoctorModel>? _cachedDoctors;

  @override
  /// getDoctors.
  Future<List<DoctorEntity>> getDoctors() async {
    try {
      // Return cached doctors if available
      if (_cachedDoctors != null) {
        return _cachedDoctors!.cast<DoctorEntity>().toList();
      }

      // Load doctors from JSON
      final jsonList = await Helpers.loadAndParseJson(_doctorsJsonPath);
      _cachedDoctors = jsonList
          .map((json) => DoctorModel.fromJson(json))
          .toList();

      return _cachedDoctors!.cast<DoctorEntity>().toList();
    } catch (e) {
      /// Exception.
      throw Exception('Failed to load doctors: $e');
    }
  }

  @override
  /// getDoctorById.
  Future<DoctorEntity?> getDoctorById(String id) async {
    try {
      final doctors = await getDoctors();
      try {
        return doctors.firstWhere((doctor) => doctor.id == id);
      } catch (e) {
        return null;
      }
    } catch (e) {
      /// Exception.
      throw Exception('Failed to get doctor by id: $e');
    }
  }

  @override
  /// getDoctorProfile.
  Future<Either<Failure, DoctorEntity>> getDoctorProfile(int doctorId) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// updateDoctorProfile.
  Future<Either<Failure, DoctorEntity>> updateDoctorProfile(
    int doctorId,
    Map<String, dynamic> doctorData,
  ) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// getDoctorQualifications.
  Future<Either<Failure, List<DoctorQualification>>> getDoctorQualifications(int doctorId) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// addQualification.
  Future<Either<Failure, DoctorQualification>> addQualification(DoctorQualification qualification) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// updateQualification.
  Future<Either<Failure, void>> updateQualification(DoctorQualification qualification) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// deleteQualification.
  Future<Either<Failure, void>> deleteQualification(int qualificationId) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// getDoctorSpecializations.
  Future<Either<Failure, List<DoctorSpecialization>>> getDoctorSpecializations(int doctorId) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// addSpecialization.
  Future<Either<Failure, DoctorSpecialization>> addSpecialization(DoctorSpecialization specialization) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// updateSpecialization.
  Future<Either<Failure, void>> updateSpecialization(DoctorSpecialization specialization) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// deleteSpecialization.
  Future<Either<Failure, void>> deleteSpecialization(int specializationId) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// getDoctorTimings.
  Future<Either<Failure, List<DoctorTiming>>> getDoctorTimings(int doctorId) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// updateDoctorTimings.
  Future<Either<Failure, void>> updateDoctorTimings(int doctorId, List<DoctorTiming> timings) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// getDoctorCertificates.
  Future<Either<Failure, List<DoctorCertificate>>> getDoctorCertificates(int doctorId) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// uploadCertificate.
  Future<Either<Failure, DoctorCertificate>> uploadCertificate(DoctorCertificate certificate, String filePath) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// deleteCertificate.
  Future<Either<Failure, void>> deleteCertificate(int certificateId) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// getAvailableSlots.
  Future<Either<Failure, List<DateTime>>> getAvailableSlots(int doctorId, DateTime date) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// checkDoctorAvailability.
  Future<Either<Failure, bool>> checkDoctorAvailability(int doctorId, DateTime date, String timeSlot) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// searchDoctors.
  Future<Either<Failure, List<DoctorEntity>>> searchDoctors({
    String? name,
    String? specialization,
    double? minRating,
    double? maxFee,
    String? location,
    bool? isAvailableNow,
  }) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// getDoctorAverageRating.
  Future<Either<Failure, double>> getDoctorAverageRating(int doctorId) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }

  @override
  /// getDoctorDashboardData.
  Future<Either<Failure, Map<String, dynamic>>> getDoctorDashboardData(int doctorId) async {
    /// Left.
    return const Left(UnknownFailure('Not implemented'));
  }
}
