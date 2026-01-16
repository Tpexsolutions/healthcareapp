// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'doctor_model.dart';

// ************************************************************************
// JsonSerializableGenerator
// ************************************************************************

DoctorModel _$DoctorModelFromJson(Map<String, dynamic> json) => DoctorModel(
  id: json['id'] as String,
  name: json['name'] as String,
  specialty: json['specialty'] as String,
  photoUrl: json['photoUrl'] as String,
  rating: (json['rating'] as num).toDouble(),
  isAvailable: json['isAvailable'] as bool,
  yearsOfExperience: (json['yearsOfExperience'] as num).toInt(),
  education: json['education'] as String,
  location: json['location'] as String,
  consultationFee: (json['consultationFee'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$DoctorModelToJson(DoctorModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'specialty': instance.specialty,
      'photoUrl': instance.photoUrl,
      'rating': instance.rating,
      'isAvailable': instance.isAvailable,
      'yearsOfExperience': instance.yearsOfExperience,
      'education': instance.education,
      'location': instance.location,
      'consultationFee': instance.consultationFee,
    };
