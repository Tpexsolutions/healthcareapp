/// lib\data\repositories\appointment_repository_backend.dart
///
/// Auto-generated documentation comments.
library appointment_repository_backend;

import 'package:tpex_healthcare/domain/entities/appointment_entity.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';
import 'package:tpex_healthcare/presentation/blocs/appointment/appointment_bloc.dart'
    show AppointmentRepository;
import 'package:tpex_healthcare/services/appointment_service.dart';

// appointment_repository_backend.dart
//
// AppointmentRepositoryBackend is an AppointmentRepository implementation that
// talks to the backend API via AppointmentService.
//
// The AppointmentBloc depends only on the AppointmentRepository interface.
// This keeps the bloc/UI decoupled from the network layer.
//
// This repository also contains small mapping helpers to convert the backend
// JSON structure into domain entities (AppointmentEntity / DoctorEntity).
class AppointmentRepositoryBackend implements AppointmentRepository {
  final AppointmentService _service;

  AppointmentRepositoryBackend({AppointmentService? service})
      : _service = service ?? AppointmentService();

  /// _mapDoctor.
  DoctorEntity _mapDoctor(Map<String, dynamic> m) {
    // Backend doctor object uses doctor profile fields.
    // Here we normalize it into the DoctorEntity used by the UI.
    final name = (m['fullName'] as String?) ?? '';

    int? parseRating(dynamic value) {
      if (value == null) return null;
      if (value is num) {
        final n = value.toInt();
        return (n >= 1 && n <= 5) ? n : null;
      }
      if (value is String) {
        final n = int.tryParse(value.trim());
        return (n != null && n >= 1 && n <= 5) ? n : null;
      }
      return null;
    }

    final specialtyRaw = (m['specialty'] as String?)?.trim() ?? '';
    final highestDegreeRaw = (m['highestDegree'] as String?)?.trim() ?? '';
    final specialty = specialtyRaw.isNotEmpty ? specialtyRaw : highestDegreeRaw;
    final instituteName = (m['instituteName'] as String?) ?? '';
    final city = (m['city'] as String?) ?? '';
    final state = (m['state'] as String?) ?? '';
    final location = [city, state].where((v) => v.trim().isNotEmpty).join(', ');

    /// DoctorEntity.
    return DoctorEntity(
      id: (m['id'] as String?) ?? '',
      name: name,
      specialty: specialty,
      photoUrl: (m['photoUrl'] as String?) ?? '',
      isAvailable: (m['isAvailable'] as bool?) ?? false,
      isOnline: (m['isOnline'] as bool?) ?? false,
      yearsOfExperience: ((m['yearsOfExperience'] as num?) ?? 0).toInt(),
      education: instituteName,
      location: location,
      consultationFee: ((m['consultationFee'] as num?) ?? 0).toInt(),
      adminRating: parseRating(m['adminRating']),
    );
  }

  /// _mapAppointment.
  AppointmentEntity _mapAppointment(Map<String, dynamic> m) {
    // Convert the backend appointment JSON into the domain entity.
    final doctorMap = (m['doctor'] as Map?)?.cast<String, dynamic>() ?? const {};

    final createdAtRaw = m['createdAt'];
    final createdAt = createdAtRaw is String
        ? DateTime.tryParse(createdAtRaw)
        : createdAtRaw is DateTime
            ? createdAtRaw
            : null;

    final rescheduledAtRaw = m['rescheduledAt'];
    final rescheduledAt = rescheduledAtRaw is String
        ? DateTime.tryParse(rescheduledAtRaw)
        : rescheduledAtRaw is DateTime
            ? rescheduledAtRaw
            : null;

    /// AppointmentEntity.
    return AppointmentEntity(
      id: (m['id'] as String?) ?? '',
      doctor: _mapDoctor(doctorMap),
      dateTime: DateTime.parse(m['dateTime'] as String),
      timeSlot: (m['timeSlot'] as String?) ?? '',
      consultationType: (m['consultationType'] as String?) ?? 'in_clinic',
      patientName: (m['patientName'] as String?) ?? 'Self',
      patientRelation: (m['patientRelation'] as String?) ?? 'self',
      patientGender: m['patientGender'] as String?,
      patientAge: (m['patientAge'] as num?)?.toInt(),
      patientContactEmail: m['patientContactEmail'] as String?,
      patientContactPhone: m['patientContactPhone'] as String?,
      fee: ((m['fee'] as num?) ?? 0).toInt(),
      status: (m['status'] as String?) ?? 'pending',
      createdAt: createdAt ?? DateTime.now(),
      paymentMethod: m['paymentMethod'] as String?,
      paymentStatus: (m['paymentStatus'] as String?) ?? 'pending',
      transactionId: m['transactionId'] as String?,
      rescheduleCount: ((m['rescheduleCount'] as num?) ?? 0).toInt(),
      rescheduledAt: rescheduledAt,
    );
  }

  @override
  /// bookAppointment.
  Future<AppointmentEntity> bookAppointment({
    required DoctorEntity doctor,
    required DateTime date,
    required String timeSlot,
    required int fee,
    String consultationType = 'in_clinic',
    String patientName = 'Self',
    String patientRelation = 'self',
    String? patientGender,
    int? patientAge,
    String? patientContactEmail,
    String? patientContactPhone,
  }) async {
    // Create a booking on the backend and map the result.
    final result = await _service.bookAppointment(
      doctorId: doctor.id,
      dateTime: date,
      timeSlot: timeSlot,
      fee: fee,
      consultationType: consultationType,
      patientName: patientName,
      patientRelation: patientRelation,
      patientGender: patientGender,
      patientAge: patientAge,
      patientContactEmail: patientContactEmail,
      patientContactPhone: patientContactPhone,
    );

    final appt = (result['appointment'] as Map?)?.cast<String, dynamic>();
    if (appt == null) {
      /// Exception.
      throw Exception('Missing appointment from server');
    }

    /// _mapAppointment.
    return _mapAppointment(appt);
  }

  @override
  /// getUserAppointments.
  Future<List<AppointmentEntity>> getUserAppointments() async {
    // Load appointments for the logged-in user.
    final result = await _service.getMyAppointments();
    final raw = (result['appointments'] as List?) ?? const [];

    final list = raw
        .map((e) => (e as Map).cast<String, dynamic>())
        .map(_mapAppointment)
        .toList(growable: false);

    list.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return list;
  }

  @override
  /// cancelAppointment.
  Future<void> cancelAppointment({
    required String appointmentId,
    String? reason,
  }) {
    return _service.cancelAppointment(appointmentId: appointmentId, reason: reason);
  }

  @override
  /// rescheduleAppointment.
  Future<void> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required String newTimeSlot,
  }) {
    return _service.rescheduleAppointment(
      appointmentId: appointmentId,
      dateTime: newDate,
      timeSlot: newTimeSlot,
    );
  }
}
