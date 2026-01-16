// appointment_bloc.dart

// This file contains the Appointment BLoC (Business Logic Component) used by
// appointment-related screens.

// Note: In this project, events and states are also declared inside this same
// file (even though there are separate placeholder files for events/states).

// High-level flow:
// - Screens dispatch events like SelectDate / SelectTimeSlot / ConfirmBooking
// - The bloc talks to AppointmentRepository (usually backed by API calls)
// - The bloc emits states so the UI can render loading, success, and error

// Common UI usage:
// - SelectDateScreen -> dispatch SelectDate
// - SelectTimeSlotScreen -> dispatch SelectTimeSlot
// - ConfirmBookingScreen / DoctorDetailScreen -> dispatch ConfirmBooking
// - MyAppointmentsScreen / DoctorAppointmentsScreen -> dispatch LoadAppointments

import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tpex_healthcare/domain/entities/appointment_entity.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';

// Events
//
// Events are the "inputs" to the bloc.
// UI screens create and dispatch these events based on user actions.
abstract class AppointmentEvent extends Equatable {
  /// AppointmentEvent.
  const AppointmentEvent();
  @override
  List<Object?> get props => [];
}

/// SelectDate.
class SelectDate extends AppointmentEvent {
  final DateTime selectedDate;
  /// SelectDate.
  const SelectDate(this.selectedDate);
  @override
  List<Object?> get props => [selectedDate];
}

/// SelectTimeSlot.
class SelectTimeSlot extends AppointmentEvent {
  final String timeSlot;
  /// SelectTimeSlot.
  const SelectTimeSlot(this.timeSlot);
  @override
  List<Object?> get props => [timeSlot];
}

/// ConfirmBooking.
class ConfirmBooking extends AppointmentEvent {
  // Booking request details.
  final DoctorEntity doctor;
  final DateTime date;
  final String timeSlot;
  final int fee;
  final String consultationType;
  final String patientName;
  final String patientRelation;
  final String? patientGender;
  final int? patientAge;
  final String? patientContactEmail;
  final String? patientContactPhone;

  /// ConfirmBooking.
  const ConfirmBooking({
    required this.doctor,
    required this.date,
    required this.timeSlot,
    required this.fee,
    this.consultationType = 'in_clinic',
    this.patientName = 'Self',
    this.patientRelation = 'self',
    this.patientGender,
    this.patientAge,
    this.patientContactEmail,
    this.patientContactPhone,
  });

  @override
  List<Object?> get props => [
        doctor,
        date,
        timeSlot,
        fee,
        consultationType,
        patientName,
        patientRelation,
        patientGender,
        patientAge,
        patientContactEmail,
        patientContactPhone,
      ];
}

/// LoadAppointments.
class LoadAppointments extends AppointmentEvent {}

/// CancelAppointment.
class CancelAppointment extends AppointmentEvent {
  final String appointmentId;
  final String? reason;

  /// CancelAppointment.
  const CancelAppointment({required this.appointmentId, this.reason});

  @override
  List<Object?> get props => [appointmentId, reason];
}

/// RescheduleAppointment.
class RescheduleAppointment extends AppointmentEvent {
  final String appointmentId;
  final DateTime newDate;
  final String newTimeSlot;

  /// RescheduleAppointment.
  const RescheduleAppointment({
    required this.appointmentId,
    required this.newDate,
    required this.newTimeSlot,
  });

  @override
  List<Object?> get props => [appointmentId, newDate, newTimeSlot];
}

// States
//
// States are the "outputs" from the bloc.
// The UI uses BlocBuilder/BlocListener to rebuild or react to these.
abstract class AppointmentState extends Equatable {
  /// AppointmentState.
  const AppointmentState();
  @override
  List<Object?> get props => [];
}

/// AppointmentInitial.
class AppointmentInitial extends AppointmentState {}

/// AppointmentLoading.
class AppointmentLoading extends AppointmentState {}

/// DateSelected.
class DateSelected extends AppointmentState {
  final DateTime selectedDate;
  /// DateSelected.
  const DateSelected(this.selectedDate);
  @override
  List<Object?> get props => [selectedDate];
}

/// TimeSlotSelected.
class TimeSlotSelected extends AppointmentState {
  final DateTime selectedDate;
  final String selectedTimeSlot;
  /// TimeSlotSelected.
  const TimeSlotSelected(this.selectedDate, this.selectedTimeSlot);
  @override
  List<Object?> get props => [selectedDate, selectedTimeSlot];
}

/// BookingConfirmed.
class BookingConfirmed extends AppointmentState {
  // Emitted right after a successful booking.
  final AppointmentEntity appointment;
  /// BookingConfirmed.
  const BookingConfirmed(this.appointment);
  @override
  List<Object?> get props => [appointment];
}

/// AppointmentsLoaded.
class AppointmentsLoaded extends AppointmentState {
  // Emitted when we have a list of appointments to show (patient or doctor list).
  final List<AppointmentEntity> appointments;
  /// AppointmentsLoaded.
  const AppointmentsLoaded(this.appointments);
  @override
  List<Object?> get props => [appointments];
}

/// AppointmentError.
class AppointmentError extends AppointmentState {
  // Generic error wrapper for appointment operations.
  final String message;
  /// AppointmentError.
  const AppointmentError(this.message);
  @override
  List<Object?> get props => [message];
}

// Bloc
//
// AppointmentBloc is responsible for:
// - Keeping temporary selection state (date/time slot)
// - Triggering backend operations (book/load/cancel/reschedule)
// - Emitting loading/success/error states for the UI
class AppointmentBloc extends Bloc<AppointmentEvent, AppointmentState> {
  final AppointmentRepository appointmentRepository;

  AppointmentBloc({required this.appointmentRepository}) : super(AppointmentInitial()) {
    on<SelectDate>(_onSelectDate);
    on<SelectTimeSlot>(_onSelectTimeSlot);
    on<ConfirmBooking>(_onConfirmBooking);
    on<LoadAppointments>(_onLoadAppointments);
    on<CancelAppointment>(_onCancelAppointment);
    on<RescheduleAppointment>(_onRescheduleAppointment);
  }

  /// _onSelectDate.
  Future<void> _onSelectDate(SelectDate event, Emitter<AppointmentState> emit) async {
    // Save the selected date in the bloc state.
    emit(DateSelected(event.selectedDate));
  }

  /// _onSelectTimeSlot.
  Future<void> _onSelectTimeSlot(SelectTimeSlot event, Emitter<AppointmentState> emit) async {
    // Only allow selecting a slot after a date is selected.
    if (state is DateSelected) {
      final dateSelected = state as DateSelected;
      emit(TimeSlotSelected(dateSelected.selectedDate, event.timeSlot));
    }
  }

  /// _onConfirmBooking.
  Future<void> _onConfirmBooking(ConfirmBooking event, Emitter<AppointmentState> emit) async {
    try {
      // Booking is an async call, so emit loading first.
      emit(AppointmentLoading());
      final appointment = await appointmentRepository.bookAppointment(
        doctor: event.doctor,
        date: event.date,
        timeSlot: event.timeSlot,
        fee: event.fee,
        consultationType: event.consultationType,
        patientName: event.patientName,
        patientRelation: event.patientRelation,
        patientGender: event.patientGender,
        patientAge: event.patientAge,
        patientContactEmail: event.patientContactEmail,
        patientContactPhone: event.patientContactPhone,
      );

      emit(BookingConfirmed(appointment));

      // After booking, reload the appointment list so appointment screens are up-to-date.
      final appointments = await appointmentRepository.getUserAppointments();
      emit(AppointmentsLoaded(appointments));
    } catch (e) {
      emit(AppointmentError('Failed to book appointment: $e'));
    }
  }

  /// _onLoadAppointments.
  Future<void> _onLoadAppointments(LoadAppointments event, Emitter<AppointmentState> emit) async {
    try {
      emit(AppointmentLoading());
      final appointments = await appointmentRepository.getUserAppointments();
      emit(AppointmentsLoaded(appointments));
    } catch (e) {
      emit(AppointmentError('Failed to load appointments: $e'));
    }
  }

  /// _onCancelAppointment.
  Future<void> _onCancelAppointment(CancelAppointment event, Emitter<AppointmentState> emit) async {
    try {
      emit(AppointmentLoading());
      await appointmentRepository.cancelAppointment(appointmentId: event.appointmentId, reason: event.reason);
      // Refresh list after cancellation.
      final appointments = await appointmentRepository.getUserAppointments();
      emit(AppointmentsLoaded(appointments));
    } catch (e) {
      emit(AppointmentError('Failed to cancel appointment: $e'));
    }
  }

  /// _onRescheduleAppointment.
  Future<void> _onRescheduleAppointment(RescheduleAppointment event, Emitter<AppointmentState> emit) async {
    try {
      emit(AppointmentLoading());
      await appointmentRepository.rescheduleAppointment(
        appointmentId: event.appointmentId,
        newDate: event.newDate,
        newTimeSlot: event.newTimeSlot,
      );
      final appointments = await appointmentRepository.getUserAppointments();
      emit(AppointmentsLoaded(appointments));
    } catch (e) {
      emit(AppointmentError('Failed to reschedule appointment: $e'));
    }
  }
}

// Repository interface
//
// AppointmentRepository is the contract the bloc uses.
// Implementations can call real APIs, local cache, or mock data.
abstract class AppointmentRepository {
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
  });
  
  /// getUserAppointments.
  Future<List<AppointmentEntity>> getUserAppointments();

  /// cancelAppointment.
  Future<void> cancelAppointment({required String appointmentId, String? reason});

  /// rescheduleAppointment.
  Future<void> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required String newTimeSlot,
  });
}
