// appointment_model.dart
// - Appointment data model
// - JSON serialization
// - Entity conversion

// AppointmentModel is the data-layer representation of an appointment.
//
// In this project the model extends AppointmentEntity, so it can be passed
// around anywhere the domain entity is expected.
//
// It provides:
// - fromJson/toJson for persistence or API payloads
// - fromEntity/toEntity helpers to convert between model and entity

import 'package:tpex_healthcare/data/models/doctor_model.dart';
import 'package:tpex_healthcare/domain/entities/appointment_entity.dart';

/// AppointmentModel.
class AppointmentModel extends AppointmentEntity {
  /// AppointmentModel.
  const AppointmentModel({
    required super.id,
    required super.doctor,
    required super.dateTime,
    required super.timeSlot,
    super.consultationType,
    super.patientName,
    super.patientRelation,
    super.patientGender,
    super.patientAge,
    required super.fee,
    required super.status,
    required super.createdAt,
    super.paymentMethod,
    super.paymentStatus,
    super.transactionId,
    super.rescheduleCount,
    super.rescheduledAt,
  });

  factory AppointmentModel.fromEntity(AppointmentEntity entity) {
    /// AppointmentModel.
    return AppointmentModel(
      id: entity.id,
      doctor: entity.doctor,
      dateTime: entity.dateTime,
      timeSlot: entity.timeSlot,
      consultationType: entity.consultationType,
      patientName: entity.patientName,
      patientRelation: entity.patientRelation,
      patientGender: entity.patientGender,
      patientAge: entity.patientAge,
      fee: entity.fee,
      status: entity.status,
      createdAt: entity.createdAt,
      paymentMethod: entity.paymentMethod,
      paymentStatus: entity.paymentStatus,
      transactionId: entity.transactionId,
      rescheduleCount: entity.rescheduleCount,
      rescheduledAt: entity.rescheduledAt,
    );
  }

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    /// AppointmentModel.
    return AppointmentModel(
      id: json['id'] as String,
      doctor: DoctorModel.fromJson(json['doctor'] as Map<String, dynamic>),
      dateTime: DateTime.parse(json['dateTime'] as String),
      timeSlot: json['timeSlot'] as String,
      consultationType: (json['consultationType'] as String?) ?? 'in_clinic',
      patientName: (json['patientName'] as String?) ?? 'Self',
      patientRelation: (json['patientRelation'] as String?) ?? 'self',
      patientGender: json['patientGender'] as String?,
      patientAge: (json['patientAge'] as num?)?.toInt(),
      fee: json['fee'] as int,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      paymentMethod: json['paymentMethod'] as String?,
      paymentStatus: (json['paymentStatus'] as String?) ?? 'pending',
      transactionId: json['transactionId'] as String?,
      rescheduleCount: (json['rescheduleCount'] as num?)?.toInt() ?? 0,
      rescheduledAt: (json['rescheduledAt'] as String?) == null
          ? null
          : DateTime.tryParse((json['rescheduledAt'] as String).toString()),
    );
  }

  /// toJson.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'doctor': DoctorModel.fromEntity(doctor).toJson(),
      'dateTime': dateTime.toIso8601String(),
      'timeSlot': timeSlot,
      'consultationType': consultationType,
      'patientName': patientName,
      'patientRelation': patientRelation,
      'patientGender': patientGender,
      'patientAge': patientAge,
      'fee': fee,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'transactionId': transactionId,
      'rescheduleCount': rescheduleCount,
      'rescheduledAt': rescheduledAt?.toIso8601String(),
    };
  }

  /// toEntity.
  AppointmentEntity toEntity() {
    /// AppointmentEntity.
    return AppointmentEntity(
      id: id,
      doctor: doctor,
      dateTime: dateTime,
      timeSlot: timeSlot,
      consultationType: consultationType,
      patientName: patientName,
      patientRelation: patientRelation,
      patientGender: patientGender,
      patientAge: patientAge,
      fee: fee,
      status: status,
      createdAt: createdAt,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus,
      transactionId: transactionId,
      rescheduleCount: rescheduleCount,
      rescheduledAt: rescheduledAt,
    );
  }
}
