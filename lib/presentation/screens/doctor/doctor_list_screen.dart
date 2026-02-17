/// lib\presentation\screens\doctor\doctor_list_screen.dart
///
/// Auto-generated documentation comments.
library doctor_list_screen;

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';
import 'package:tpex_healthcare/presentation/screens/doctor/doctor_detail_screen.dart';
import 'package:tpex_healthcare/presentation/widgets/app_search_field.dart';
import 'package:tpex_healthcare/presentation/widgets/filter_icon_button.dart';
import 'package:tpex_healthcare/services/doctor_service.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

// DoctorListScreen shows the list of doctors available in the app.
//
// Features:
// - Search by name/specialty/location/education
// - Simple symptom-to-specialty matching (e.g. "fever" -> general physician)
// - Filters (availability, specialty, experience, fee range)
// - Tap a doctor to open DoctorDetailScreen
class DoctorListScreen extends StatefulWidget {
  /// DoctorListScreen.
  const DoctorListScreen({super.key});

  @override
  /// createState.
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

/// _DoctorListScreenState.
class _DoctorListScreenState extends State<DoctorListScreen> {
  // Loaded doctor list from backend.
  late Future<List<DoctorEntity>> _doctorsFuture;

  StreamSubscription<void>? _doctorStatusChangedSub;

  // Search query typed by the user.
  final TextEditingController _searchController = TextEditingController();

  final TextEditingController _locationFilterController = TextEditingController();

  // Backend API wrapper.
  final DoctorService _doctorService = DoctorService();

  final Map<String, int> _selectedRatings = {};
  final Set<String> _savingRatings = <String>{};

  String? _role;

  // Filter settings.
  String? _selectedSpecialty;
  int? _minRating;
 

  @override
  /// initState.
  void initState() {
    super.initState();
    // Load doctors when the screen opens.
    _doctorsFuture = _fetchDoctors();

    _loadRole();

    _doctorStatusChangedSub = DoctorService.doctorStatusChanged.listen((_) {
      if (!mounted) return;
      setState(() {
        _doctorsFuture = _fetchDoctors();
      });
    });
  }

  Future<void> _loadRole() async {
    final role = await StorageService.getUserRole();
    if (!mounted) return;
    setState(() {
      _role = role?.toString().trim().toLowerCase();
    });
  }

  Future<void> _submitRating({required String doctorId, required int rating}) async {
    if (doctorId.trim().isEmpty) return;
    if (rating < 1 || rating > 5) return;
    if (_savingRatings.contains(doctorId)) return;

    setState(() {
      _savingRatings.add(doctorId);
    });

    try {
      await _doctorService.rateDoctor(doctorId: doctorId, rating: rating);
      if (!mounted) return;
      setState(() {
        _selectedRatings.remove(doctorId);
        _doctorsFuture = _fetchDoctors();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _selectedRatings.remove(doctorId);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _savingRatings.remove(doctorId);
        });
      }
    }
  }

  @override
  /// dispose.
  void dispose() {
    _doctorStatusChangedSub?.cancel();
    _searchController.dispose();
    _locationFilterController.dispose();
    super.dispose();
  }

  /// _filterDoctors.
  List<DoctorEntity> _filterDoctors(List<DoctorEntity> doctors) {
    final query = _searchController.text.trim().toLowerCase();
    final locationQuery = _locationFilterController.text.trim().toLowerCase();

    // A small “smart search” mapping that tries to translate common symptoms
    // into likely specialties. This is intentionally simple and local-only.
    final symptomToSpecialties = <String, List<String>>{
      'fever': ['Pediatrician', 'General Physician', 'Physician'],
      'skin': ['Dermatologist'],
      'skin problem': ['Dermatologist'],
      'back pain': ['Orthopedic Surgeon', 'Orthopedics'],
      'heart': ['Cardiologist'],
      'stomach': ['Gastroenterologist'],
      'diabetes': ['Endocrinologist'],
      'eye': ['Ophthalmologist'],
      'mental': ['Psychiatrist'],
      'anxiety': ['Psychiatrist'],
      'depression': ['Psychiatrist'],
    };

    List<String> symptomSpecialties = const [];
    if (query.isNotEmpty) {
      for (final entry in symptomToSpecialties.entries) {
        if (query.contains(entry.key)) {
          symptomSpecialties = entry.value;
          break;
        }
      }
    }

    return doctors.where((d) {
      // “Hard” filters first (cheap checks).
      if (_minRating != null) {
        final rating = d.averageRating ?? (d.adminRating?.toDouble() ?? 0);
        if (rating < _minRating!) return false;
      }
      if (locationQuery.isNotEmpty) {
        if (!d.location.toLowerCase().contains(locationQuery)) return false;
      }
      if (_selectedSpecialty != null && _selectedSpecialty!.isNotEmpty) {
        if (d.specialty.toLowerCase() != _selectedSpecialty!.toLowerCase()) {
          return false;
        }
      }

      if (query.isEmpty) return true;

      final haystack = (
        '${d.name} ${d.specialty} ${d.location} ${d.education}'
      ).toLowerCase();

      // “Soft” match: query appears in any of the main searchable fields.
      if (haystack.contains(query)) return true;
      if (symptomSpecialties.isNotEmpty) {
        // “Symptom” match: if query contains a known symptom keyword, match any
        // doctor whose specialty is in the mapped set.
        return symptomSpecialties
            .map((s) => s.toLowerCase())
            .contains(d.specialty.toLowerCase());
      }
      return false;
    }).toList(growable: false);
  }

  /// _openFilters.
  Future<void> _openFilters(List<DoctorEntity> doctors) async {
    final specialties = doctors
        .map((d) => d.specialty)
        .where((s) => s.trim().isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) {
        /// StatefulBuilder.
        return StatefulBuilder(
          builder: (context, setSheetState) {
            /// SafeArea.
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          /// Expanded.
                          const Expanded(
                            child: Text(
                              'Filters',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _selectedSpecialty = null;
                                _minRating = null;
                                _locationFilterController.clear();
                              });
                              Navigator.pop(context);
                            },
                            child: IntrinsicHeight(
                              child: Text(
                                'Reset',
                                style: TextStyle(fontSize: 16, color: AppColors.primary),
                              ),
                            ),
                          ),
                        ],
                      ),
                      /// SizedBox.
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int?>(
                        initialValue: _minRating,
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('Any rating'),
                          ),
                          ...List.generate(
                            5,
                            (i) => DropdownMenuItem<int?>(
                              value: i + 1,
                              child: Text('${i + 1}+'),
                            ),
                          ),
                        ],
                        onChanged: (v) {
                          setSheetState(() => _minRating = v);
                          setState(() => _minRating = v);
                        },
                        decoration: const InputDecoration(
                          labelText: 'Minimum rating',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      /// SizedBox.
                      const SizedBox(height: 8),
                      TextField(
                        controller: _locationFilterController,
                        decoration: const InputDecoration(
                          labelText: 'Location',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) {
                          setSheetState(() {});
                          setState(() {});
                        },
                      ),
                      /// SizedBox.
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String?>(
                        initialValue: _selectedSpecialty,
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All specialties'),
                          ),
                          ...specialties.map(
                            (s) => DropdownMenuItem<String?>(
                              value: s,
                              child: Text(s),
                            ),
                          ),
                        ],
                        onChanged: (v) {
                          // Keep bottom-sheet UI responsive and keep parent state
                          // in sync with it.
                          setSheetState(() => _selectedSpecialty = v);
                          setState(() => _selectedSpecialty = v);
                        },
                        decoration: const InputDecoration(
                          labelText: 'Specialty',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      /// SizedBox.
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text('Apply'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// _fetchDoctors.
  Future<List<DoctorEntity>> _fetchDoctors() {
    return _doctorService.getDoctors();
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Scaffold.
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FutureBuilder<List<DoctorEntity>>(
          future: _doctorsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              /// Center.
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              /// _ErrorState.
              return _ErrorState(
                onRetry: () => setState(() {
                  _doctorsFuture = _fetchDoctors();
                }),
              );
            }

            final doctors = snapshot.data ?? const <DoctorEntity>[];
            if (doctors.isEmpty) {
              /// _EmptyState.
              return _EmptyState(
                onRetry: () => setState(() {
                  _doctorsFuture = _fetchDoctors();
                }),
              );
            }
            final filtered = _filterDoctors(doctors);

            /// CustomScrollView.
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: AppSearchField(
                            controller: _searchController,
                            hintText: 'Search by name, speciality, symptom…',
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        /// SizedBox.
                        const SizedBox(width: 10),
                        FilterIconButton(
                          onPressed: () => _openFilters(doctors),
                        ),
                      ],
                    ),
                  ),
                ),
                if (filtered.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _NoMatchesState(
                      onOpenFilters: () => _openFilters(doctors),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final itemIndex = index ~/ 2;
                          if (index.isOdd) return const SizedBox(height: 12);
                          final doctor = filtered[itemIndex];
                          /// _DoctorListTile.
                          return _DoctorListTile(
                            doctor: doctor,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DoctorDetailScreen(doctor: doctor),
                                ),
                              );
                            },
                            isPatient: (_role ?? '').toLowerCase() == 'patient',
                            selectedRating: _selectedRatings[doctor.id],
                            isSavingRating: _savingRatings.contains(doctor.id),
                            onRate: (rating) {
                              if ((_role ?? '').toLowerCase() != 'patient') return;
                              setState(() {
                                _selectedRatings[doctor.id] = rating;
                              });
                              _submitRating(doctorId: doctor.id, rating: rating);
                            },
                          );
                        },
                        childCount: filtered.isEmpty ? 0 : (filtered.length * 2) - 1,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// _DoctorListTile.
class _DoctorListTile extends StatelessWidget {
  final DoctorEntity doctor;
  final VoidCallback onTap;
  final bool isPatient;
  final int? selectedRating;
  final bool isSavingRating;
  final ValueChanged<int> onRate;

  /// _DoctorListTile.
  const _DoctorListTile({
    required this.doctor,
    required this.onTap,
    required this.isPatient,
    required this.selectedRating,
    required this.isSavingRating,
    required this.onRate,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final feeText = doctor.consultationFee <= 0
        ? 'Fee varies'
        : '₹${doctor.consultationFee}';

    final isOffline = doctor.isOnline == false;

    final avg = doctor.averageRating ?? (doctor.adminRating?.toDouble() ?? 0);
    final displayValue = (selectedRating != null) ? selectedRating!.toDouble() : avg;

    /// InkWell.
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, AppColors.primarySoft],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.outline),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DoctorAvatar(path: doctor.photoUrl),
                /// SizedBox.
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor.name,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      /// SizedBox.
                      const SizedBox(height: 4),
                      Text(
                        doctor.specialty.trim().isEmpty ? 'Not specified' : doctor.specialty,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      /// SizedBox.
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              doctor.location.trim().isEmpty ? 'Nearby' : doctor.location,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      /// SizedBox.
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _AvailabilityChip(isAvailable: doctor.isAvailable),
                          Text(
                            '${doctor.yearsOfExperience} yrs exp',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            feeText,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w900,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                /// SizedBox.
                const SizedBox(width: 10),
                SizedBox(
                  width: 100,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Star rating at the top
                      SizedBox(
                        width: 80,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: List.generate(5, (i) {
                            final star = i + 1;
                            final selected = displayValue >= star;
                            final icon = Icon(
                              selected ? Icons.star : Icons.star_border,
                              size: 12,
                              color: selected ? Colors.amber : Colors.grey,
                            );

                            if (!isPatient) return icon;

                            return GestureDetector(
                              onTap: isSavingRating ? null : () => onRate(star),
                              behavior: HitTestBehavior.opaque,
                              child: Padding(
                                padding: const EdgeInsets.all(2),
                                child: icon,
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Book button at the bottom
                      SizedBox(
                        height: 32,
                        child: ElevatedButton(
                          onPressed: isOffline ? null : onTap,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isOffline ? AppColors.surfaceVariant : AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            isOffline ? 'Offline' : 'Book',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// _NoMatchesState.
class _NoMatchesState extends StatelessWidget {
  final VoidCallback onOpenFilters;

  /// _NoMatchesState.
  const _NoMatchesState({required this.onOpenFilters});

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Center.
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: AppColors.outline),
              ),
              child: const Icon(
                Iconsax.user_search,
                size: 46,
                color: AppColors.primary,
              ),
            ),
            /// SizedBox.
            const SizedBox(height: 14),
            Text(
              'No matching doctors',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
              textAlign: TextAlign.center,
            ),
            /// SizedBox.
            const SizedBox(height: 8),
            Text(
              'Try a different search or adjust your filters to discover the right specialist.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
            /// SizedBox.
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: onOpenFilters,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Open filters'),
            ),
          ],
        ),
      ),
    );
  }
}

/// _DoctorAvatar.
class _DoctorAvatar extends StatelessWidget {
  final String path;

  /// _DoctorAvatar.
  const _DoctorAvatar({required this.path});

  @override
  /// build.
  Widget build(BuildContext context) {
    final normalized = path.trim();
    /// ClipRRect.
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 64,
        height: 64,
        color: AppColors.surfaceVariant,
        child: normalized.isEmpty
            ? const Icon(Icons.person, color: AppColors.textTertiary)
            : (normalized.startsWith('assets/')
                ? Image.asset(
                    normalized,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.person,
                      color: AppColors.textTertiary,
                    ),
                  )
                : Image.network(
                    normalized,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.person,
                      color: AppColors.textTertiary,
                    ),
                  )),
      ),
    );
  }
}

/// _AvailabilityChip.
class _AvailabilityChip extends StatelessWidget {
  final bool isAvailable;

  /// _AvailabilityChip.
  const _AvailabilityChip({required this.isAvailable});

  @override
  /// build.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = isAvailable ? AppColors.success : AppColors.warning;
    final label = isAvailable ? 'Available' : 'Busy';

    /// Container.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: textTheme.labelMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// _EmptyState.
class _EmptyState extends StatelessWidget {
  final VoidCallback onRetry;

  /// _EmptyState.
  const _EmptyState({required this.onRetry});

  @override
  /// build.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    /// Center.
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            /// Icon.
            const Icon(Iconsax.user_search, size: 64, color: AppColors.textTertiary),
            /// SizedBox.
            const SizedBox(height: 12),
            Text(
              'No doctors to show',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            /// SizedBox.
            const SizedBox(height: 6),
            Text(
              'Please try again.',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            /// SizedBox.
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

/// _ErrorState.
class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;

  /// _ErrorState.
  const _ErrorState({required this.onRetry});

  @override
  /// build.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    /// Center.
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            /// Icon.
            const Icon(Iconsax.danger, size: 64, color: AppColors.error),
            /// SizedBox.
            const SizedBox(height: 12),
            Text(
              'Could not load doctors',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            /// SizedBox.
            const SizedBox(height: 6),
            Text(
              'Please retry. We will connect this to APIs later.',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            /// SizedBox.
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
