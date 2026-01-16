/// lib\presentation\screens\home\widgets\home_services_section.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/core/constants/app_text_styles.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';
import 'package:tpex_healthcare/presentation/widgets/app_search_field.dart';
import 'package:tpex_healthcare/presentation/widgets/loading_indicator.dart';
import 'package:tpex_healthcare/services/doctor_service.dart';

// home_services_section.dart
//
// HomeServicesSection is the main "content" block on the HomeScreen.
//
// It combines multiple small UI sections:
// - A promo image carousel
// - Two primary service cards (physical appointment / online consultation)
// - A category grid (currently "coming soon" placeholders)
// - A small preview list of doctors (top 3 from API)
// - A "Best Offer" section (static promo cards)
//
// Navigation is not hardcoded here. The parent passes callbacks so this widget
// can be reused in different contexts without owning routing logic.
class HomeServicesSection extends StatefulWidget {
  // Parent-provided callbacks.
  final VoidCallback onBookDoctorVisit;
  final VoidCallback onOnlineConsultation;
  final ValueChanged<String> onComingSoon;

  /// HomeServicesSection.
  const HomeServicesSection({
    super.key,
    required this.onBookDoctorVisit,
    required this.onOnlineConsultation,
    required this.onComingSoon,
  });

  @override
  /// createState.
  State<HomeServicesSection> createState() => _HomeServicesSectionState();
}

/// _HomeServicesSectionState.
class _HomeServicesSectionState extends State<HomeServicesSection> {
  // Controls the promo carousel PageView.
  final PageController _promoController = PageController();

  // Current promo page index (used for indicator dots).
  int _promoIndex = 0;

  // Doctors are fetched once and displayed as a small preview list.
  late Future<List<DoctorEntity>> _doctorsFuture;

  // Backend service wrapper.
  final DoctorService _doctorService = DoctorService();

  // Local-only favourite state (not persisted).
  final Set<String> _fav = <String>{};

  @override
  /// initState.
  void initState() {
    super.initState();
    // Start fetching doctors when this widget is created.
    _doctorsFuture = _fetchDoctors();
  }

  @override
  /// dispose.
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  /// _fetchDoctors.
  Future<List<DoctorEntity>> _fetchDoctors() {
    // Loads the doctor list from backend.
    return _doctorService.getDoctors();
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Column.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top promo slider.
        _PromoCarousel(
          controller: _promoController,
          index: _promoIndex,
          onPageChanged: (v) => setState(() => _promoIndex = v),
        ),
        /// SizedBox.
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _ServiceCard(
                // Opens doctor list / booking flow.
                title: 'Physical Appointment',
                subtitle: 'At Hospital',
                imageAsset: 'assets/images/image2sl.png',
                onTap: widget.onBookDoctorVisit,
              ),
            ),
            /// SizedBox.
            const SizedBox(width: 12),
            Expanded(
              child: _ServiceCard(
                // Opens online consultation flow.
                title: 'Online Consult',
                subtitle: 'Connect Now',
                imageAsset: 'assets/images/image3sl.png',
                onTap: widget.onOnlineConsultation,
              ),
            ),
          ],
        ),
        /// SizedBox.
        const SizedBox(height: 20),
        // Category section (currently routed to "coming soon").
        _SectionHeader(
          title: 'Find Doctor for your Problem',
        ),
        /// SizedBox.
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 18,
            mainAxisSpacing: 18,
            childAspectRatio: 0.86,
          ),
          itemCount: _cats.length,
          itemBuilder: (context, i) {
            final c = _cats[i];
            /// _CategoryTile.
            return _CategoryTile(
              label: c.label,
              icon: c.icon,
              color: c.color,
              // For now categories are just UI; parent decides what "coming soon" does.
              onTap: () => widget.onComingSoon(c.label),
            );
          },
        ),
        /// SizedBox.
        const SizedBox(height: 18),
        // Doctors preview section.
        _SectionHeader(
          title: 'Doctors',
          actionLabel: 'See All',
          onAction: widget.onBookDoctorVisit,
        ),
        /// SizedBox.
        const SizedBox(height: 12),
        FutureBuilder<List<DoctorEntity>>(
          future: _doctorsFuture,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              // Loading placeholder.
              return const _SkeletonCard(height: 98);
            }

            if (snap.hasError) {
              // Inline error state with retry.
              return _ErrorInline(
                message: 'Could not load doctors',
                onRetry: () => setState(() => _doctorsFuture = _fetchDoctors()),
              );
            }

            final doctors = snap.data ?? const <DoctorEntity>[];
            if (doctors.isEmpty) {
              // Inline empty state with refresh.
              return _EmptyInline(
                message: 'No doctors found',
                onRetry: () => setState(() => _doctorsFuture = _fetchDoctors()),
              );
            }

            // Only show a small subset on the home screen.
            final top = doctors.take(3).toList(growable: false);
            /// Column.
            return Column(
              children: [
                for (final d in top) ...[
                  _DoctorCard(
                    doctor: d,
                    isFavourite: _fav.contains(d.id),
                    onFavouriteTap: () {
                      // Toggle local favourite (visual only).
                      setState(() {
                        if (_fav.contains(d.id)) {
                          _fav.remove(d.id);
                        } else {
                          _fav.add(d.id);
                        }
                      });
                    },
                    // Tapping a doctor card uses the same callback as "See All".
                    onTap: widget.onBookDoctorVisit,
                  ),
                  /// SizedBox.
                  const SizedBox(height: 12),
                ],
              ],
            );
          },
        ),
        /// SizedBox.
        const SizedBox(height: 18),
        // Static promo section at the bottom.
        _BestOffer(onTap: () => widget.onComingSoon('Best Offer')),
      ],
    );
  }
}

/// _ErrorInline.
class _ErrorInline extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  /// _ErrorInline.
  const _ErrorInline({required this.message, required this.onRetry});

  @override
  /// build.
  Widget build(BuildContext context) {
    // Small inline error message used inside the Home screen sections.
    // The retry button lets the parent widget re-trigger the Future.
    final textTheme = Theme.of(context).textTheme;
    /// Container.
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          /// Icon.
          const Icon(Icons.error_outline, color: AppColors.error),
          /// SizedBox.
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

/// _EmptyInline.
class _EmptyInline extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  /// _EmptyInline.
  const _EmptyInline({required this.message, required this.onRetry});

  @override
  /// build.
  Widget build(BuildContext context) {
    // Small inline empty state (used when the API returns no items).
    final textTheme = Theme.of(context).textTheme;
    /// Container.
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          /// Icon.
          const Icon(Icons.info_outline, color: AppColors.textTertiary),
          /// SizedBox.
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Refresh'),
          ),
        ],
      ),
    );
  }
}

/// _SearchBar.
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onTap;

  /// _SearchBar.
  const _SearchBar({required this.controller, required this.onTap});

  @override
  /// build.
  Widget build(BuildContext context) {
    return AppSearchField(
      controller: controller,
      hintText: 'Search',
      readOnly: true,
      onTap: onTap,
    );
  }
}

/// _PromoCarousel.
class _PromoCarousel extends StatelessWidget {
  final PageController controller;
  final int index;
  final ValueChanged<int> onPageChanged;

  /// _PromoCarousel.
  const _PromoCarousel({
    required this.controller,
    required this.index,
    required this.onPageChanged,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    // Simple local asset carousel used as a promo banner.
    const pages = [
      'assets/images/image1sl.png',
      'assets/images/image2sl.png',
      'assets/images/image3sl.png',
      'assets/images/image1sl.png',
    ];
    final textTheme = Theme.of(context).textTheme;

    /// SizedBox.
    return SizedBox(
      height: 155,
      child: PageView.builder(
        controller: controller,
        onPageChanged: onPageChanged,
        itemCount: pages.length,
        itemBuilder: (context, i) {
          /// LayoutBuilder.
          return LayoutBuilder(
            builder: (context, constraints) {
              final leftWidth = (constraints.maxWidth * 0.46).clamp(120.0, 170.0);

              /// ClipRRect.
              return ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  color: AppColors.primary,
                  child: Stack(
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: leftWidth,
                            height: double.infinity,
                            child: Image.asset(
                              pages[i],
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: Colors.white.withValues(alpha: 0.12),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(14, 18, 14, 34),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Looking for\nSpecialist Doctors?',
                                    textAlign: TextAlign.right,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      height: 1.2,
                                    ),
                                  ),
                                  /// SizedBox.
                                  const SizedBox(height: 6),
                                  Text(
                                    'Schedule an appointment with\nour top doctors.',
                                    textAlign: TextAlign.right,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      fontWeight: FontWeight.w600,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(pages.length, (d) {
                                final active = d == index;
                                /// AnimatedContainer.
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.symmetric(horizontal: 3),
                                  width: active ? 14 : 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? AppColors.primary
                                        : AppColors.outlineVariant,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                );
                              }),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// _ServiceCard.
class _ServiceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imageAsset;
  final VoidCallback onTap;

  /// _ServiceCard.
  const _ServiceCard({
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.onTap,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    // Clickable card used for main home services.
    final textTheme = Theme.of(context).textTheme;
    /// InkWell.
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        height: 122,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outline),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            /// Positioned.
            const Positioned(
              top: 10,
              right: 10,
              child: _AsteriskDecoration(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        /// SizedBox.
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  /// SizedBox.
                  const SizedBox(width: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: 96,
                      height: 86,
                      child: Image.asset(
                        imageAsset,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: AppColors.surfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// _AsteriskDecoration.
class _AsteriskDecoration extends StatelessWidget {
  /// _AsteriskDecoration.
  const _AsteriskDecoration();

  @override
  /// build.
  Widget build(BuildContext context) {
    // Small decorative icon used inside the service cards.
    return Icon(
      Icons.ac_unit_rounded,
      size: 22,
      color: AppColors.primary.withValues(alpha: 0.55),
    );
  }
}

/// _SectionHeader.
class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// _SectionHeader.
  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    // Reusable header row with a title and a right-side action link.
    final textTheme = Theme.of(context).textTheme;
    final showAction = (actionLabel ?? '').trim().isNotEmpty && onAction != null;
    /// Row.
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (showAction)
          InkWell(
            onTap: onAction,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Text(
                actionLabel!,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// _Cat.
class _Cat {
  final String label;
  final IconData icon;
  final Color color;

  /// _Cat.
  const _Cat(this.label, this.icon, this.color);
}

const _cats = <_Cat>[
  // Static list of categories displayed on home.
  _Cat('Dentistry', Icons.medical_services, Color(0xFFEF4444)),
  _Cat('Cardiology', Icons.favorite, Color(0xFF22C55E)),
  _Cat('Pulmonology', Icons.air, Color(0xFFF59E0B)),
  _Cat('General', Icons.health_and_safety, Color(0xFF8B5CF6)),
  _Cat('Neurology', Icons.psychology, Color(0xFF3B82F6)),
  _Cat('Gastrology', Icons.spa, Color(0xFFA855F7)),
  _Cat('Laboratory', Icons.science, Color(0xFFF43F5E)),
  _Cat('Vaccination', Icons.vaccines, Color(0xFF06B6D4)),
];

/// _CategoryTile.
class _CategoryTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  /// _CategoryTile.
  const _CategoryTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    // Category tile that shows an icon + short label.
    final textTheme = Theme.of(context).textTheme;
    /// InkWell.
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 12,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          /// SizedBox.
          const SizedBox(height: 10),
          Text(
            label,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// _DoctorCard.
class _DoctorCard extends StatelessWidget {
  final DoctorEntity doctor;
  final bool isFavourite;
  final VoidCallback onFavouriteTap;
  final VoidCallback onTap;

  /// _DoctorCard.
  const _DoctorCard({
    required this.doctor,
    required this.isFavourite,
    required this.onFavouriteTap,
    required this.onTap,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    // A compact doctor preview card for the home screen.
    final textTheme = Theme.of(context).textTheme;
    /// InkWell.
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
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
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: _doctorImage(doctor.photoUrl),
                ),
              ),
              /// SizedBox.
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            doctor.name,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        InkWell(
                          onTap: onFavouriteTap,
                          borderRadius: BorderRadius.circular(999),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              isFavourite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 20,
                              color: isFavourite
                                  ? AppColors.primary
                                  : AppColors.textTertiary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    /// SizedBox.
                    const SizedBox(height: 4),
                    Text(
                      doctor.specialty,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    /// SizedBox.
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        /// Icon.
                        const Icon(Icons.location_on_outlined,
                            size: 14, color: AppColors.textTertiary),
                        /// SizedBox.
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            doctor.education,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textTertiary,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    /// SizedBox.
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        /// Icon.
                        const Icon(Icons.star, size: 16, color: Colors.amber),
                        /// SizedBox.
                        const SizedBox(width: 6),
                        Text(
                          doctor.rating.toStringAsFixed(1),
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        /// SizedBox.
                        const SizedBox(width: 10),
                        Text(
                          '1,872 Reviews',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.textTertiary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// _doctorImage.
  Widget _doctorImage(String url) {
    // Handles different image sources:
    // - Empty URL -> fallback asset
    // - assets/* -> local asset
    // - http(s) URL -> network image
    const fallback = 'assets/images/image4sl.png';
    final resolved = url.trim();
    if (resolved.isEmpty) {
      return Image.asset(fallback, fit: BoxFit.cover);
    }
    if (resolved.startsWith('assets/')) {
      return Image.asset(
        resolved,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Image.asset(fallback, fit: BoxFit.cover),
      );
    }
    if (!resolved.startsWith('http')) {
      return Image.asset(fallback, fit: BoxFit.cover);
    }
    return Image.network(
      resolved,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Image.asset(fallback, fit: BoxFit.cover),
    );
  }
}

/// _BestOffer.
class _BestOffer extends StatelessWidget {
  final VoidCallback onTap;

  /// _BestOffer.
  const _BestOffer({required this.onTap});

  @override
  /// build.
  Widget build(BuildContext context) {
    // Promotional section shown at the bottom of Home.
    final textTheme = Theme.of(context).textTheme;
    /// Container.
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Best Offer',
              style: textTheme.titleSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
            /// SizedBox.
            const SizedBox(height: 4),
            Text(
              'Explore deals, Offers for your health',
              style: textTheme.bodySmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
                fontWeight: FontWeight.w600,
              ),
            ),
            /// SizedBox.
            const SizedBox(height: 12),
            SizedBox(
              height: 150,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: 2,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  /// _OfferCard.
                  return _OfferCard(
                    imageAsset: index.isEven
                        ? 'assets/images/image2sl.png'
                        : 'assets/images/image3sl.png',
                    onTap: onTap,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// _OfferCard.
class _OfferCard extends StatelessWidget {
  final String imageAsset;
  final VoidCallback onTap;

  /// _OfferCard.
  const _OfferCard({required this.imageAsset, required this.onTap});

  @override
  /// build.
  Widget build(BuildContext context) {
    // One offer tile inside the "Best Offer" horizontal list.
    final textTheme = Theme.of(context).textTheme;
    /// InkWell.
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        width: 220,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Best Your\nAPPOINTMENT',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                        height: 1.1,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    /// SizedBox.
                    const SizedBox(height: 6),
                    Text(
                      'Advance facilities with\nhi-tech equipments',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    /// Spacer.
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'CALL US NOW',
                        style: textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              /// SizedBox.
              const SizedBox(width: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 92,
                  height: double.infinity,
                  child: Image.asset(
                    imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.surfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// _SkeletonCard.
class _SkeletonCard extends StatelessWidget {
  final double height;

  /// _SkeletonCard.
  const _SkeletonCard({required this.height});

  @override
  /// build.
  Widget build(BuildContext context) {
    // Simple blank card used as a loading placeholder.
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outline),
      ),
    );
  }
}
