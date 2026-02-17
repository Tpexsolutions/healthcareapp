// doctor_entity.dart
 //
 // DoctorEntity is a lightweight domain model used by the UI for doctor listing
 // and booking flows.
 //
 // It contains the core information a patient needs to browse doctors:
 // - name/specialty/education/location
 // - availability
 // - consultation fee
 class DoctorEntity {
  final String id;
  final String name;
  final String specialty;
  final String photoUrl;
  final bool isAvailable;
  final bool isOnline;
  final int yearsOfExperience;
  final String education;
  final String location;
  final int consultationFee;
  final int? adminRating;
  final double? averageRating;
  final int? ratingCount;

  /// DoctorEntity.
  const DoctorEntity({
    required this.id,
    required this.name,
    required this.specialty,
    required this.photoUrl,
    required this.isAvailable,
    this.isOnline = false,
    required this.yearsOfExperience,
    required this.education,
    required this.location,
    this.consultationFee = 0,
    this.adminRating,
    this.averageRating,
    this.ratingCount,
  });
}
