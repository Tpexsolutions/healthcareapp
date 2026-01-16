// doctor_event.dart
 //
 // Events for DoctorBloc.
 // UI dispatches these to load the doctor list or run a search.
 abstract class DoctorEvent {}

 // Load the full doctor list.
 class FetchDoctors extends DoctorEvent {
 }

 // Search within the doctor list by a text query.
 class SearchDoctors extends DoctorEvent {
  final String query;
  SearchDoctors(this.query);
 }
