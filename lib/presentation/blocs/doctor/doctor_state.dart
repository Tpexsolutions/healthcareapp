/// lib\presentation\blocs\doctor\doctor_state.dart
///
/// Auto-generated documentation comments.
import '../../../domain/entities/doctor_entity.dart';

// doctor_state.dart
//
// States emitted by DoctorBloc.
// Screens can show a loader, error, or list depending on the state.
abstract class DoctorState {}

// Initial idle state.
class DoctorInitial extends DoctorState {}

// Emitted while loading/searching.
class DoctorsLoading extends DoctorState {}

// Emitted when doctors are loaded successfully.
class DoctorsLoaded extends DoctorState {
  final List<DoctorEntity> doctors;
  DoctorsLoaded(this.doctors);
}

// Emitted when something fails.
class DoctorError extends DoctorState {
  final String message;
  DoctorError(this.message);
}
