/// lib\domain\entities\doctor_entities.dart
///
/// Auto-generated documentation comments.
import 'package:equatable/equatable.dart';

// doctor_entities.dart
//
// This file contains richer doctor-related domain entities used for profile
// management and admin/doctor features.
//
// These are separate from DoctorEntity (doctor_entity.dart) which is a
// lightweight model used for browsing/booking.
//
// Entities included:
// - DoctorQualification: degrees/institutes
// - DoctorSpecialization: specialties with experience
// - DoctorTiming: weekly availability
// - DoctorCertificate: uploaded certificates and verification status
// - DoctorBooking: an appointment/booking record in the domain layer

class DoctorQualification extends Equatable {
  final int? id;
  final int doctorId;
  final String degree;
  final String institute;
  final int? yearOfCompletion;
  final String? additionalDetails;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// DoctorQualification.
  const DoctorQualification({
    this.id,
    required this.doctorId,
    required this.degree,
    required this.institute,
    this.yearOfCompletion,
    this.additionalDetails,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [id, doctorId, degree, institute];
}

/// DoctorSpecialization.
class DoctorSpecialization extends Equatable {
  final int? id;
  final int doctorId;
  final String specialization;
  final int? yearsOfExperience;
  final String? description;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// DoctorSpecialization.
  const DoctorSpecialization({
    this.id,
    required this.doctorId,
    required this.specialization,
    this.yearsOfExperience,
    this.description,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [id, doctorId, specialization];
}

/// DoctorTiming.
class DoctorTiming extends Equatable {
  final int? id;
  final int doctorId;
  final String dayOfWeek; // 'monday' to 'sunday'
  final bool isAvailable;
  final String? startTime;
  final String? endTime;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// DoctorTiming.
  const DoctorTiming({
    this.id,
    required this.doctorId,
    required this.dayOfWeek,
    this.isAvailable = true,
    this.startTime,
    this.endTime,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [id, doctorId, dayOfWeek];
}

/// DoctorCertificate.
class DoctorCertificate extends Equatable {
  final int? id;
  final int doctorId;
  final String certificateName;
  final String certificateUrl;
  final String? issuingOrganization;
  final DateTime? issueDate;
  final DateTime? expiryDate;
  final bool isVerified;
  final DateTime? verifiedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// DoctorCertificate.
  const DoctorCertificate({
    this.id,
    required this.doctorId,
    required this.certificateName,
    required this.certificateUrl,
    this.issuingOrganization,
    this.issueDate,
    this.expiryDate,
    this.isVerified = false,
    this.verifiedAt,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [id, doctorId, certificateName];
}

/// DoctorBooking.
class DoctorBooking extends Equatable {
  final int? id;
  final int patientId;
  final int doctorId;
  final DateTime bookingDate;
  final String timeSlot;
  final String status; // 'pending', 'confirmed', 'cancelled', 'completed'
  final String? consultationType; // 'in_person', 'video_call', 'voice_call'
  final String? notes;
  final String? diagnosis;
  final String? prescription;
  final DateTime? followUpDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// DoctorBooking.
  const DoctorBooking({
    this.id,
    required this.patientId,
    required this.doctorId,
    required this.bookingDate,
    required this.timeSlot,
    this.status = 'pending',
    this.consultationType,
    this.notes,
    this.diagnosis,
    this.prescription,
    this.followUpDate,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [id, patientId, doctorId, bookingDate, timeSlot];
}
