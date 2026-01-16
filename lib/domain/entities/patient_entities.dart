/// lib\domain\entities\patient_entities.dart
///
/// Auto-generated documentation comments.
import 'package:equatable/equatable.dart';

// patient_entities.dart
//
// Domain entities related to patients.
// These are used to represent medical information and documents in a
// platform-agnostic way.
//
// Entities included:
// - MedicalRecord: a patient's health background summary
// - PatientSharedRecord: files shared with a doctor (reports/scans/etc.)
// - Prescription / PrescriptionMedication: doctor prescriptions

class MedicalRecord extends Equatable {
  final int? id;
  final int patientId;
  final String? allergies;
  final String? currentMedications;
  final String? pastMedications;
  final String? chronicDiseases;
  final String? injuries;
  final String? surgeries;
  final String? familyMedicalHistory;
  final String? additionalNotes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// MedicalRecord.
  const MedicalRecord({
    this.id,
    required this.patientId,
    this.allergies,
    this.currentMedications,
    this.pastMedications,
    this.chronicDiseases,
    this.injuries,
    this.surgeries,
    this.familyMedicalHistory,
    this.additionalNotes,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [id, patientId];
}

/// PatientSharedRecord.
class PatientSharedRecord extends Equatable {
  final int? id;
  final int patientId;
  final int doctorId;
  final String recordType; // 'prescription', 'report', 'scan', 'other'
  final String title;
  final String? description;
  final String fileUrl;
  final String? fileType; // 'pdf', 'image', 'document', etc.
  final DateTime? recordDate;
  final bool isShared;
  final DateTime? sharedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// PatientSharedRecord.
  const PatientSharedRecord({
    this.id,
    required this.patientId,
    required this.doctorId,
    required this.recordType,
    required this.title,
    this.description,
    required this.fileUrl,
    this.fileType,
    this.recordDate,
    this.isShared = false,
    this.sharedAt,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [id, patientId, doctorId, recordType];
}

/// Prescription.
class Prescription extends Equatable {
  final int? id;
  final int doctorId;
  final int patientId;
  final int? bookingId;
  final String? diagnosis;
  final String? notes;
  final DateTime? followUpDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Prescription.
  const Prescription({
    this.id,
    required this.doctorId,
    required this.patientId,
    this.bookingId,
    this.diagnosis,
    this.notes,
    this.followUpDate,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [id, doctorId, patientId, bookingId];
}

/// PrescriptionMedication.
class PrescriptionMedication extends Equatable {
  final int? id;
  final int prescriptionId;
  final String medicineName;
  final String? dosage;
  final String? frequency;
  final String? duration;
  final String? instructions;
  final bool isAfterMeal;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// PrescriptionMedication.
  const PrescriptionMedication({
    this.id,
    required this.prescriptionId,
    required this.medicineName,
    this.dosage,
    this.frequency,
    this.duration,
    this.instructions,
    this.isAfterMeal = true,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [id, prescriptionId, medicineName];
}
