/// lib\presentation\blocs\doctor\doctor_bloc.dart
///
/// Auto-generated documentation comments.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'doctor_event.dart';
import 'doctor_state.dart';

// doctor_bloc.dart
//
// DoctorBloc is intended to manage doctor list/search state for the UI.
//
// Current implementation note:
// - This bloc is a placeholder and uses a short Future.delayed to simulate loading.
// - It emits an empty doctor list.
//
// In a full implementation, this bloc would call a DoctorRepository/DoctorService
// to load doctors and emit DoctorsLoaded with real data.
class DoctorBloc extends Bloc<DoctorEvent, DoctorState> {
  DoctorBloc() : super(DoctorInitial()) {
    on<FetchDoctors>((event, emit) async {
      // Simulated fetch of doctor list.
      emit(DoctorsLoading());
      await Future.delayed(const Duration(seconds: 1));
      emit(DoctorsLoaded([]));
    });

    on<SearchDoctors>((event, emit) async {
      // Simulated search of doctors.
      emit(DoctorsLoading());
      await Future.delayed(const Duration(seconds: 1));
      emit(DoctorsLoaded([]));
    });
  }
}
