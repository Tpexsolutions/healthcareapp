/// lib\presentation\screens\doctor\doctor_profile_screen.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entities.dart';
import 'package:tpex_healthcare/services/doctor_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

// DoctorProfileScreen displays a doctor's full profile information.
//
// It is used as a read-only profile page (info, about, qualifications, etc.).
// It also includes a "Book Appointment" button.
//
// If the logged-in user is a doctor, the screen checks the current doctor's id
// and prevents booking an appointment with themselves.
class DoctorProfileScreen extends StatelessWidget {
  final Doctor doctor;
  
  /// DoctorProfileScreen.
  const DoctorProfileScreen({
    Key? key,
    required this.doctor,
  }) : super(key: key);

  @override
  /// build.
  Widget build(BuildContext context) {
    // Load role and current doctor id (only when role is doctor).
    Future<Map<String, String?>> loadContext() async {
      final role = (await StorageService.getUserRole())?.trim();
      String? currentDoctorId;

      if (role == 'doctor') {
        try {
          final res = await DoctorService().getMyDoctorProfile();
          final id = (res['doctor'] is Map) ? (res['doctor']['id']?.toString() ?? '') : '';
          currentDoctorId = id.trim().isEmpty ? null : id.trim();
        } catch (_) {
          currentDoctorId = null;
        }
      }

      return {
        'role': role,
        'currentDoctorId': currentDoctorId,
      };
    }

    return FutureBuilder<Map<String, String?>>(
      future: loadContext(),
      builder: (context, snapshot) {
        final role = (snapshot.data?['role'] ?? '').trim();
        final currentDoctorId = (snapshot.data?['currentDoctorId'] ?? '').trim();

        final profileDoctorId = doctor.id.toString();
        final isSelfBooking = role == 'doctor' && currentDoctorId.isNotEmpty && currentDoctorId == profileDoctorId;

        /// Scaffold.
        return Scaffold(
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Doctor Info Section
                  _buildInfoSection(context),
                  
                  /// SizedBox.
                  const SizedBox(height: 24),
                  
                  // About Section
                  _buildAboutSection(context),
                  
                  /// SizedBox.
                  const SizedBox(height: 24),
                  
                  // Specializations
                  _buildSpecializationsSection(context),
                  
                  /// SizedBox.
                  const SizedBox(height: 24),
                  
                  // Qualifications
                  _buildQualificationsSection(context),
                  
                  /// SizedBox.
                  const SizedBox(height: 24),
                  
                  // Availability
                  _buildAvailabilitySection(context),
                  
                  /// SizedBox.
                  const SizedBox(height: 24),
                  
                  // Book Appointment Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isSelfBooking
                          ? () {
                              // Doctors cannot book an appointment with themselves.
                              ScaffoldMessenger.of(context).showSnackBar(
                                /// SnackBar.
                                const SnackBar(content: Text('You cannot book an appointment with yourself')),
                              );
                            }
                          : () {
                              // TODO: Implement book appointment.
                              // This should navigate into the main booking flow (for example
                              // DoctorDetailScreen or AppointmentScreen) and pass the selected doctor.
                            },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Book Appointment',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// _buildInfoSection.
  Widget _buildInfoSection(BuildContext context) {
    final specializationsText =
        doctor.specializations?.map((e) => e.specialization).join(', ') ?? '';
    final educationText = doctor.qualifications?.firstOrNull?.degree ?? '';
    final showSpecializations = specializationsText.trim().isNotEmpty &&
        specializationsText.trim().toLowerCase() != educationText.trim().toLowerCase();

    /// Row.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Doctor Image
        CircleAvatar(
          radius: 40,
          backgroundImage: NetworkImage(
            doctor.profileImageUrl ?? 'https://via.placeholder.com/80?text=DR',
          ),
        ),
        /// SizedBox.
        const SizedBox(width: 16),
        // Doctor Details
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dr. ${doctor.fullName}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              /// SizedBox.
              const SizedBox(height: 4),
              if (showSpecializations) ...[
                Text(
                  specializationsText,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                /// SizedBox.
                const SizedBox(height: 4),
              ],
              Row(
                children: [
                  /// Icon.
                  const Icon(Icons.location_on_outlined, size: 16),
                  /// SizedBox.
                  const SizedBox(width: 4),
                  Text(
                    '${doctor.hospitalName} • ${doctor.location}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// _buildAboutSection.
  Widget _buildAboutSection(BuildContext context) {
    /// Column.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About Doctor',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        /// SizedBox.
        const SizedBox(height: 8),
        Text(
          doctor.bio ?? 'No bio available',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        /// SizedBox.
        const SizedBox(height: 12),
        _buildInfoRow(Icons.medical_services_outlined, 'Experience', '${doctor.yearsOfExperience ?? 0} years'),
        _buildInfoRow(Icons.school_outlined, 'Education', doctor.qualifications?.firstOrNull?.degree ?? 'Not specified'),
        _buildInfoRow(Icons.language_outlined, 'Languages', doctor.languages?.join(', ') ?? 'English'),
        _buildInfoRow(Icons.monetization_on_outlined, 'Fees', '₹${doctor.consultationFee?.toStringAsFixed(2) ?? 'N/A'}'),
      ],
    );
  }

  /// _buildSpecializationsSection.
  Widget _buildSpecializationsSection(BuildContext context) {
    final specializations = doctor.specializations;
    if (specializations == null || specializations.isEmpty) {
      return const SizedBox.shrink();
    }

    /// Column.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Specializations',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        /// SizedBox.
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: specializations.map((spec) => Chip(
            label: Text(spec.specialization),
            backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            labelStyle: TextStyle(
              color: Theme.of(context).colorScheme.primary,
            ),
          )).toList(),
        ),
      ],
    );
  }

  /// _buildQualificationsSection.
  Widget _buildQualificationsSection(BuildContext context) {
    final qualifications = doctor.qualifications;
    if (qualifications == null || qualifications.isEmpty) {
      return const SizedBox.shrink();
    }

    /// Column.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Education & Qualifications',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        /// SizedBox.
        const SizedBox(height: 8),
        ...qualifications.map((qualification) => Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                qualification.degree,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '${qualification.institute} • ${qualification.yearOfCompletion ?? ''}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (qualification.additionalDetails != null) ...[
                /// SizedBox.
                const SizedBox(height: 2),
                Text(
                  qualification.additionalDetails!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        )).toList(),
      ],
    );
  }

  /// _buildAvailabilitySection.
  Widget _buildAvailabilitySection(BuildContext context) {
    final timings = doctor.availability;
    if (timings == null || timings.isEmpty) {
      return const SizedBox.shrink();
    }

    /// timingFor.
    DoctorTiming? timingFor(String day) {
      for (final t in timings) {
        if (t.dayOfWeek.toLowerCase() == day) return t;
      }
      return null;
    }

    // Group by day
    final Map<String, DoctorTiming?> days = {
      'Monday': timingFor('monday'),
      'Tuesday': timingFor('tuesday'),
      'Wednesday': timingFor('wednesday'),
      'Thursday': timingFor('thursday'),
      'Friday': timingFor('friday'),
      'Saturday': timingFor('saturday'),
      'Sunday': timingFor('sunday'),
    };

    /// Column.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Availability',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        /// SizedBox.
        const SizedBox(height: 8),
        ...days.entries.map((entry) {
          final timing = entry.value;
          /// Padding.
          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(entry.key),
                if (timing != null && timing.isAvailable)
                  Text('${timing.startTime} - ${timing.endTime}')
                else
                  /// Text.
                  const Text('Not available', style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  /// _buildInfoRow.
  Widget _buildInfoRow(IconData icon, String label, String value) {
    /// Padding.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          /// SizedBox.
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }
}

// Extension for nullable list firstOrNull
extension ListExtension<T> on List<T>? {
  T? get firstOrNull => this?.isNotEmpty == true ? this!.first : null;
}

// Mock Doctor class for frontend development
// This will be replaced with actual API integration later
class Doctor {
  final int id;
  final String fullName;
  final String? profileImageUrl;
  final String? bio;
  final String? hospitalName;
  final String? location;
  final double? rating;
  final int? reviewCount;
  final int? yearsOfExperience;
  final double? consultationFee;
  final List<String>? languages;
  final List<DoctorSpecialization>? specializations;
  final List<DoctorQualification>? qualifications;
  final List<DoctorTiming>? availability;
  
  /// Doctor.
  const Doctor({
    required this.id,
    required this.fullName,
    this.profileImageUrl,
    this.bio,
    this.hospitalName,
    this.location,
    this.rating,
    this.reviewCount,
    this.yearsOfExperience,
    this.consultationFee,
    this.languages,
    this.specializations,
    this.qualifications,
    this.availability,
  });
  
  // Mock data generator for frontend development
  factory Doctor.mock() {
    /// Doctor.
    return Doctor(
      id: 1,
      fullName: 'Sarah Johnson',
      profileImageUrl: 'https://randomuser.me/api/portraits/women/44.jpg',
      bio: 'Dr. Sarah Johnson is a board-certified cardiologist with over 15 years of experience in treating heart conditions. She specializes in interventional cardiology and has performed over 1,000 successful procedures.',
      hospitalName: 'City General Hospital',
      location: 'New York, USA',
      rating: 4.8,
      reviewCount: 124,
      yearsOfExperience: 15,
      consultationFee: 120.00,
      languages: ['English', 'Spanish', 'French'],
      specializations: [
        DoctorSpecialization(
          doctorId: 1,
          specialization: 'Cardiology',
          yearsOfExperience: 15,
          description: 'Interventional Cardiology',
        ),
        DoctorSpecialization(
          doctorId: 1,
          specialization: 'Internal Medicine',
          yearsOfExperience: 15,
        ),
      ],
      qualifications: [
        DoctorQualification(
          doctorId: 1,
          degree: 'MD in Cardiology',
          institute: 'Harvard Medical School',
          yearOfCompletion: 2008,
        ),
        DoctorQualification(
          doctorId: 1,
          degree: 'Board Certified in Internal Medicine',
          institute: 'American Board of Internal Medicine',
          yearOfCompletion: 2010,
        ),
      ],
      availability: [
        DoctorTiming(
          doctorId: 1,
          dayOfWeek: 'monday',
          isAvailable: true,
          startTime: '09:00 AM',
          endTime: '05:00 PM',
        ),
        DoctorTiming(
          doctorId: 1,
          dayOfWeek: 'tuesday',
          isAvailable: true,
          startTime: '09:00 AM',
          endTime: '05:00 PM',
        ),
        DoctorTiming(
          doctorId: 1,
          dayOfWeek: 'wednesday',
          isAvailable: true,
          startTime: '09:00 AM',
          endTime: '12:00 PM',
        ),
        DoctorTiming(
          doctorId: 1,
          dayOfWeek: 'thursday',
          isAvailable: true,
          startTime: '09:00 AM',
          endTime: '05:00 PM',
        ),
        DoctorTiming(
          doctorId: 1,
          dayOfWeek: 'friday',
          isAvailable: true,
          startTime: '09:00 AM',
          endTime: '05:00 PM',
        ),
        DoctorTiming(
          doctorId: 1,
          dayOfWeek: 'saturday',
          isAvailable: false,
        ),
        DoctorTiming(
          doctorId: 1,
          dayOfWeek: 'sunday',
          isAvailable: false,
        ),
      ],
    );
  }
}
