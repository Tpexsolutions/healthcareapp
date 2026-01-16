/// lib\data\models\doctor_model.dart
///
/// Auto-generated documentation comments.
import 'package:json_annotation/json_annotation.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';

// doctor_model.dart
//
// DoctorModel is the data-layer representation of a doctor.
//
// In this project the model extends DoctorEntity, so it can be used anywhere a
// DoctorEntity is expected.
//
// It uses json_serializable code generation (see doctor_model.g.dart) to
// convert between Dart objects and JSON maps.
part 'doctor_model.g.dart';

@JsonSerializable()
/// DoctorModel.
class DoctorModel extends DoctorEntity {
  /// DoctorModel.
  const DoctorModel({
    required String id,
    required String name,
    required String specialty,
    required String photoUrl,
    required double rating,
    required bool isAvailable,
    required int yearsOfExperience,
    required String education,
    required String location,
    required int consultationFee,
  }) : super(
          id: id,
          name: name,
          specialty: specialty,
          photoUrl: photoUrl,
          rating: rating,
          isAvailable: isAvailable,
          yearsOfExperience: yearsOfExperience,
          education: education,
          location: location,
          consultationFee: consultationFee,
        );

  factory DoctorModel.fromJson(Map<String, dynamic> json) =>
      _$DoctorModelFromJson(json);

  @override
  /// toJson.
  Map<String, dynamic> toJson() => _$DoctorModelToJson(this);

  // Factory method to create a DoctorModel from a DoctorEntity
  factory DoctorModel.fromEntity(DoctorEntity entity) {
    /// DoctorModel.
    return DoctorModel(
      id: entity.id,
      name: entity.name,
      specialty: entity.specialty,
      photoUrl: entity.photoUrl,
      rating: entity.rating,
      isAvailable: entity.isAvailable,
      yearsOfExperience: entity.yearsOfExperience,
      education: entity.education,
      location: entity.location,
      consultationFee: entity.consultationFee,
    );
  }
}
