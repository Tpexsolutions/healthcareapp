// appointment_local_ds.dart
// - Appointment local data source
// - Hive operations for appointment
// - Local storage methods

import 'package:hive_flutter/hive_flutter.dart';
import 'package:tpex_healthcare/data/models/appointment_model.dart';
import 'package:tpex_healthcare/domain/entities/appointment_entity.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';

// AppointmentLocalDataSource is responsible for saving and reading appointments
// from local storage using Hive.

// Storage approach:
// - Appointments are stored as JSON maps (produced by AppointmentModel.toJson)
// - The Hive key is the appointment id
class AppointmentLocalDataSource {
  static const String _boxName = 'appointmentsBox';

  /// _getBox.
  Future<Box> _getBox() async {
    // Open the Hive box lazily when needed.
    return await Hive.openBox(_boxName);
  }

  /// saveAppointment.
  Future<void> saveAppointment(AppointmentEntity appointment) async {
    // Save/overwrite an appointment by id.
    try {
      final box = await _getBox();
      final model = AppointmentModel.fromEntity(appointment);
      await box.put(appointment.id, model.toJson());
    } catch (e) {
      /// Exception.
      throw Exception('Failed to save appointment: $e');
    }
  }

  /// saveAppointmentFromParams.
  Future<void> saveAppointmentFromParams({
    required String id,
    required DoctorEntity doctor,
    required DateTime dateTime,
    required String timeSlot,
    String consultationType = 'in_clinic',
    String patientName = 'Self',
    String patientRelation = 'self',
    String? patientGender,
    int? patientAge,
    required int fee,
    String paymentStatus = 'paid',
    String? paymentMethod,
    String? transactionId,
  }) async {
    // Convenience helper to build an AppointmentEntity and save it.
    try {
      final appointment = AppointmentEntity(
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
        status: 'confirmed',
        createdAt: DateTime.now(),
        paymentStatus: paymentStatus,
        paymentMethod: paymentMethod,
        transactionId: transactionId,
      );
      /// saveAppointment.
      await saveAppointment(appointment);
    } catch (e) {
      /// Exception.
      throw Exception('Failed to save appointment: $e');
    }
  }

  /// getAppointments.
  Future<List<AppointmentEntity>> getAppointments() async {
    // Read all stored appointments.
    try {
      final box = await _getBox();
      final appointments = <AppointmentEntity>[];

      for (var key in box.keys) {
        final json = box.get(key) as Map<String, dynamic>;
        final model = AppointmentModel.fromJson(json);
        appointments.add(model.toEntity());
      }

      // Sort by dateTime (newest first)
      appointments.sort((a, b) => b.dateTime.compareTo(a.dateTime));
      return appointments;
    } catch (e) {
      /// Exception.
      throw Exception('Failed to get appointments: $e');
    }
  }

  /// getAppointmentById.
  Future<AppointmentEntity?> getAppointmentById(String id) async {
    // Read a single appointment by id.
    try {
      final box = await _getBox();
      final json = box.get(id) as Map<String, dynamic>?;
      if (json == null) return null;
      final model = AppointmentModel.fromJson(json);
      return model.toEntity();
    } catch (e) {
      /// Exception.
      throw Exception('Failed to get appointment: $e');
    }
  }

  /// deleteAppointment.
  Future<void> deleteAppointment(String id) async {
    // Delete a single appointment.
    try {
      final box = await _getBox();
      await box.delete(id);
    } catch (e) {
      /// Exception.
      throw Exception('Failed to delete appointment: $e');
    }
  }

  /// clearAllAppointments.
  Future<void> clearAllAppointments() async {
    // Clear all locally stored appointments.
    try {
      final box = await _getBox();
      await box.clear();
    } catch (e) {
      /// Exception.
      throw Exception('Failed to clear appointments: $e');
    }
  }

  /// getBookedSlotsForDate.
  Future<List<String>> getBookedSlotsForDate({
    required String doctorId,
    required DateTime date,
  }) async {
    // Helper used to prevent double-booking a slot locally.
    try {
      final box = await _getBox();
      final slots = <String>[];

      for (var key in box.keys) {
        final json = box.get(key) as Map<String, dynamic>;
        final model = AppointmentModel.fromJson(json);

        final sameDoctor = model.doctor.id == doctorId;
        final sameDay = model.dateTime.year == date.year &&
            model.dateTime.month == date.month &&
            model.dateTime.day == date.day;
        final isCancelled =
            model.status.toLowerCase() == 'cancelled';

        if (sameDoctor && sameDay && !isCancelled) {
          slots.add(model.timeSlot);
        }
      }

      return slots;
    } catch (e) {
      /// Exception.
      throw Exception('Failed to fetch booked slots: $e');
    }
  }
}
