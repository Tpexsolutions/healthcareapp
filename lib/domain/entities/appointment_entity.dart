// appointment_entity.dart
// - Appointment entity class
// - Domain model definition
//
// AppointmentEntity represents a booked appointment as used throughout the app.
//
// It is a pure domain model:
// - No JSON logic here (that lives in the data layer models)
// - Used by UI/BLoCs to display and update appointments
//
// Important fields:
// - id: Unique identifier for the appointment
// - doctor: The doctor assigned to the appointment
// - dateTime: The date and time of the appointment
// - status: The current status of the appointment (e.g. confirmed, cancelled, completed)
//
// copyWith is used to create an updated AppointmentEntity while keeping
// the object immutable. It allows you to update specific fields while keeping
// the rest of the object unchanged.
import 'package:equatable/equatable.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';

/// AppointmentEntity.
class AppointmentEntity extends Equatable {
  final String id;
  final DoctorEntity doctor;
  final DateTime dateTime;
  final String timeSlot;
  final String consultationType; // 'in_clinic', 'online_video', 'online_chat'
  final String patientName;
  final String patientRelation; // 'self', 'family'
  final String? patientGender; // 'male', 'female', 'other'
  final int? patientAge;
  final String? patientContactEmail;
  final String? patientContactPhone;
  final int fee;
  final String status; // 'confirmed', 'cancelled', 'completed'
  final DateTime createdAt;
  final String? paymentMethod;
  final String paymentStatus; // 'paid', 'pending', 'failed'
  final String? transactionId;
  final int rescheduleCount;
  final DateTime? rescheduledAt;

  /// AppointmentEntity.
  const AppointmentEntity({
    required this.id,
    required this.doctor,
    required this.dateTime,
    required this.timeSlot,
    this.consultationType = 'in_clinic',
    this.patientName = 'Self',
    this.patientRelation = 'self',
    this.patientGender,
    this.patientAge,
    this.patientContactEmail,
    this.patientContactPhone,
    required this.fee,
    required this.status,
    required this.createdAt,
    this.paymentMethod,
    this.paymentStatus = 'pending',
    this.transactionId,
    this.rescheduleCount = 0,
    this.rescheduledAt,
  });

  /// copyWith.
  AppointmentEntity copyWith({
    // copyWith is used to create an updated AppointmentEntity while keeping
    // the object immutable.
    String? status,
    String? timeSlot,
    DateTime? dateTime,
    String? consultationType,
    String? patientName,
    String? patientRelation,
    String? patientGender,
    int? patientAge,
    String? patientContactEmail,
    String? patientContactPhone,
    String? paymentMethod,
    String? paymentStatus,
    String? transactionId,
    int? rescheduleCount,
    DateTime? rescheduledAt,
  }) {
    /// AppointmentEntity.
    return AppointmentEntity(
      id: id,
      doctor: doctor,
      dateTime: dateTime ?? this.dateTime,
      timeSlot: timeSlot ?? this.timeSlot,
      consultationType: consultationType ?? this.consultationType,
      patientName: patientName ?? this.patientName,
      patientRelation: patientRelation ?? this.patientRelation,
      patientGender: patientGender ?? this.patientGender,
      patientAge: patientAge ?? this.patientAge,
      patientContactEmail: patientContactEmail ?? this.patientContactEmail,
      patientContactPhone: patientContactPhone ?? this.patientContactPhone,
      fee: fee,
      status: status ?? this.status,
      createdAt: createdAt,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      transactionId: transactionId ?? this.transactionId,
      rescheduleCount: rescheduleCount ?? this.rescheduleCount,
      rescheduledAt: rescheduledAt ?? this.rescheduledAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        doctor,
        dateTime,
        timeSlot,
        consultationType,
        patientName,
        patientRelation,
        patientGender,
        patientAge,
        patientContactEmail,
        patientContactPhone,
        fee,
        status,
        createdAt,
        paymentMethod,
        paymentStatus,
        transactionId,
        rescheduleCount,
        rescheduledAt,
      ];
}
