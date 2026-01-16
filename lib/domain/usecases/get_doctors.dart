// get_doctors.dart
// - Get doctors use case
// - Business logic for fetching doctors
//
// In clean architecture, a use case is a small unit of business logic.
// This one simply delegates to DoctorRepository.getDoctors().
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';
import 'package:tpex_healthcare/domain/repositories/doctor_repository.dart';

/// GetDoctors.
class GetDoctors {
  final DoctorRepository repository;

  GetDoctors(this.repository);

  /// call.
  Future<List<DoctorEntity>> call() async {
    return await repository.getDoctors();
  }
}
