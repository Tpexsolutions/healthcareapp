/// lib\domain\repositories\appointment_repository.dart
///
/// Auto-generated documentation comments.
import 'package:tpex_healthcare/core/errors/failure.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entities.dart';

// appointment_repository.dart
//
// AppointmentRepository is a domain-layer contract for appointment operations.
//
// Implementations live in the data layer and can call:
// - remote APIs (backend)
// - local cache (Hive)
// - or mocked data
//
// Methods return Either<Failure, T> to standardize error handling.

abstract class AppointmentRepository {
  // Appointment Booking Operations
  // -----------------------------
  // Methods for booking, rescheduling, and cancelling appointments

  // Book an appointment
  Future<Either<Failure, DoctorBooking>> bookAppointment({
    required int patientId,
    required int doctorId,
    required DateTime date,
    required String timeSlot,
    String? consultationType,
    String? notes,
  });

  // Get appointment by ID
  Future<Either<Failure, DoctorBooking>> getAppointment(int appointmentId);
  
  // Update appointment status
  Future<Either<Failure, void>> updateAppointmentStatus({
    required int appointmentId,
    required String status, // 'confirmed', 'cancelled', 'completed'
    String? cancellationReason,
  });
  
  // Reschedule appointment
  Future<Either<Failure, DoctorBooking>> rescheduleAppointment({
    required int appointmentId,
    required DateTime newDate,
    required String newTimeSlot,
    String? reason,
  });
  
  // Get patient's appointments
  Future<Either<Failure, List<DoctorBooking>>> getPatientAppointments({
    required int patientId,
    String? status, // 'upcoming', 'past', 'cancelled'
    DateTime? startDate,
    DateTime? endDate,
  });
  
  // Get doctor's appointments
  Future<Either<Failure, List<DoctorBooking>>> getDoctorAppointments({
    required int doctorId,
    String? status, // 'upcoming', 'past', 'cancelled'
    DateTime? date,
  });
  
  // Add prescription to appointment
  Future<Either<Failure, void>> addPrescription({
    required int appointmentId,
    required String diagnosis,
    required List<Map<String, dynamic>> medications,
    String? notes,
    DateTime? followUpDate,
  });
  
  // Get appointment history for a patient
  Future<Either<Failure, List<DoctorBooking>>> getAppointmentHistory({
    required int patientId,
    int? doctorId,
    DateTime? startDate,
    DateTime? endDate,
  });
  
  // Cancel an appointment
  Future<Either<Failure, void>> cancelAppointment({
    required int appointmentId,
    required String reason,
  });
  
  // Check if a time slot is available
  Future<Either<Failure, bool>> isTimeSlotAvailable({
    required int doctorId,
    required DateTime date,
    required String timeSlot,
  });
  
  // Get available time slots for a doctor on a specific date
  Future<Either<Failure, List<String>>> getAvailableTimeSlots({
    required int doctorId,
    required DateTime date,
  });
  
  // Send appointment reminder
  Future<Either<Failure, void>> sendAppointmentReminder(int appointmentId);
}
