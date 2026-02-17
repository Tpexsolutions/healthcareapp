/// lib\data\repositories\appointment_repository_impl.dart
///
/// Auto-generated documentation comments.
import 'package:tpex_healthcare/domain/entities/appointment_entity.dart';
import 'package:tpex_healthcare/data/datasources/local/appointment_local_ds.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';
import 'package:tpex_healthcare/presentation/blocs/appointment/appointment_bloc.dart'
    show AppointmentRepository;

// appointment_repository_impl.dart
//
// AppointmentRepositoryImpl is a local (Hive-backed) implementation of
// AppointmentRepository.
//
// It is useful for demo/offline mode:
// - bookAppointment writes an appointment into local storage
// - getUserAppointments reads all locally saved appointments
// - cancel/reschedule update the stored appointment
//
// The AppointmentBloc can work with either this repository (local) or the
// backend repository (AppointmentRepositoryBackend) because both implement
// the same interface.
class AppointmentRepositoryImpl implements AppointmentRepository {
  final AppointmentLocalDataSource _localDataSource;

  AppointmentRepositoryImpl({AppointmentLocalDataSource? localDataSource})
      : _localDataSource = localDataSource ?? AppointmentLocalDataSource();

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
    // In local mode we generate an ID and save directly to Hive.
    final id = 'appt_${DateTime.now().millisecondsSinceEpoch}';
    await _localDataSource.saveAppointmentFromParams(
      id: id,
      doctor: doctor,
      dateTime: date,
      timeSlot: timeSlot,
      fee: fee,
      consultationType: consultationType,
      patientName: patientName,
      patientRelation: patientRelation,
      patientGender: patientGender,
      patientAge: patientAge,
      paymentMethod: 'Demo',
      paymentStatus: 'paid',
      transactionId: 'txn_${DateTime.now().millisecondsSinceEpoch}',
    );

    final saved = await _localDataSource.getAppointmentById(id);
    if (saved == null) {
      /// Exception.
      throw Exception('Failed to save appointment');
    }
    return saved;
  }

  @override
  /// getUserAppointments.
  Future<List<AppointmentEntity>> getUserAppointments() {
    // Load all locally saved appointments.
    return _localDataSource.getAppointments();
  }

  @override
  /// cancelAppointment.
  Future<void> cancelAppointment({required String appointmentId, String? reason}) async {
    // Mark appointment as cancelled locally.
    final existing = await _localDataSource.getAppointmentById(appointmentId);
    if (existing == null) {
      /// Exception.
      throw Exception('Appointment not found');
    }
    await _localDataSource.saveAppointment(existing.copyWith(status: 'cancelled'));
  }

  @override
  /// rescheduleAppointment.
  Future<void> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required String newTimeSlot,
  }) async {
    // Update the stored appointment with a new date/time.
    final existing = await _localDataSource.getAppointmentById(appointmentId);
    if (existing == null) {
      /// Exception.
      throw Exception('Appointment not found');
    }

    if (existing.rescheduleCount >= 1) {
      /// Exception.
      throw Exception('Appointment can only be rescheduled once');
    }

    await _localDataSource.saveAppointment(
      existing.copyWith(
        dateTime: newDate,
        timeSlot: newTimeSlot,
        status: 'confirmed',
        rescheduleCount: existing.rescheduleCount + 1,
        rescheduledAt: DateTime.now(),
      ),
    );
  }
}
