/// lib\presentation\screens\home\widgets\home_services_section.dart
///
/// Auto-generated documentation comments.
library home_services_section;

import 'package:flutter/material.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/domain/entities/doctor_entity.dart';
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
  final Widget? betweenProblemAndDoctors;
  final bool showFindDoctor;

  /// HomeServicesSection.
  const HomeServicesSection({
    super.key,
    required this.onBookDoctorVisit,
    required this.onOnlineConsultation,
    required this.onComingSoon,
    this.betweenProblemAndDoctors,
    this.showFindDoctor = true,
  });

  @override
  /// createState.
  State<HomeServicesSection> createState() => _HomeServicesSectionState();
}

/// _HomeServicesSectionState.
class _HomeServicesSectionState extends State<HomeServicesSection> {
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
        const _HeroBanner(),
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
                title: 'Online consultation',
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
        if (widget.showFindDoctor) ...[
          const _SectionHeader(
            title: 'Find Doctor',
          ),
          /// SizedBox.
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final crossAxisCount = w < 480 ? 3 : 4;
              final spacing = w < 360 ? 10.0 : 12.0;
              final textScale = MediaQuery.textScaleFactorOf(context).clamp(1.0, 1.4);
              final baseExtent = w < 360 ? 112.0 : 114.0;
              final tileExtent = baseExtent + ((textScale - 1.0) * 18.0);

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: spacing,
                  mainAxisExtent: tileExtent,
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
              );
            },
          ),
        ],
        if (widget.betweenProblemAndDoctors != null) ...[
          const SizedBox(height: 14),
          widget.betweenProblemAndDoctors!,
        ],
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
            final sorted = List<DoctorEntity>.from(doctors);
            sorted.sort((a, b) {
              final byExp = b.yearsOfExperience.compareTo(a.yearsOfExperience);
              if (byExp != 0) return byExp;

              final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
              if (byName != 0) return byName;

              return a.id.compareTo(b.id);
            });
            final top = sorted.take(3).toList(growable: false);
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

/// _PromoCarousel.
class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.25);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmall = constraints.maxWidth < 360;
        final leftWidth = (constraints.maxWidth * 0.46).clamp(120.0, 180.0);
        final headlineSize = isSmall ? 20.0 : 24.0;
        final subtitleSize = isSmall ? 12.5 : 13.5;
        final bannerHeight = ((isSmall ? 176.0 : 168.0) * textScale).clamp(168.0, 260.0);
        final gapAfterHeadline = isSmall ? 6.0 : 8.0;
        final gapAfterSubtitle = isSmall ? 8.0 : 10.0;

        return SizedBox(
          height: bannerHeight,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Container(
              decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
              child: Stack(
                children: [
                  Positioned(
                    top: -50,
                    right: -40,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.10),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -70,
                    right: 30,
                    child: Container(
                      width: 190,
                      height: 190,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.07),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                            colors: [
                              Colors.white.withValues(alpha: 0.10),
                              Colors.transparent,
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      SizedBox(
                        width: leftWidth,
                        height: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/images/image1sl.png',
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                              errorBuilder: (_, __, ___) => Container(
                                color: Colors.white.withValues(alpha: 0.12),
                              ),
                            ),
                            Positioned.fill(
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.centerRight,
                                      end: Alignment.centerLeft,
                                      colors: [
                                        AppColors.primaryDark.withValues(alpha: 0.35),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Care that feels\npersonal.',
                                textAlign: TextAlign.right,
                                style: textTheme.titleLarge?.copyWith(
                                  fontSize: headlineSize,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  height: 1.05,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: gapAfterHeadline),
                              Text(
                                'Find doctors. Compare specialties. Book fast.',
                                textAlign: TextAlign.right,
                                style: textTheme.bodySmall?.copyWith(
                                  fontSize: subtitleSize,
                                  color: Colors.white.withValues(alpha: 0.92),
                                  fontWeight: FontWeight.w600,
                                  height: 1.25,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: gapAfterSubtitle),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BannerPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _BannerPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              height: 1.0,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth;
        final compact = cardWidth < 190;

        final padding = compact
            ? const EdgeInsets.fromLTRB(12, 12, 12, 0)
            : const EdgeInsets.fromLTRB(14, 14, 14, 0);

        final imageHeight =
            (cardWidth * (compact ? 0.52 : 0.48)).clamp(96.0, 145.0);

        final baseTitleSize = textTheme.titleSmall?.fontSize ?? 14.0;
        final baseSubtitleSize = textTheme.bodySmall?.fontSize ?? 12.0;

        final titleStyle = textTheme.titleSmall?.copyWith(
          fontSize: baseTitleSize * (compact ? 0.92 : 1.0),
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
          height: 1.12,
        );

        final subtitleStyle = textTheme.bodySmall?.copyWith(
          fontSize: baseSubtitleSize * (compact ? 0.95 : 1.0),
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w700,
          height: 1.12,
        );

        return ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Ink(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white,
                      AppColors.primarySoft.withValues(alpha: 0.45),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.outline.withValues(alpha: 0.85),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: padding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: titleStyle,
                            maxLines: compact ? 3 : 2,
                            overflow: TextOverflow.clip,
                            softWrap: true,
                          ),
                          /// SizedBox.
                          const SizedBox(height: 6),
                          Text(
                            subtitle,
                            style: subtitleStyle,
                            maxLines: compact ? 2 : 1,
                            overflow: TextOverflow.clip,
                            softWrap: true,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      height: 1,
                      color: AppColors.outline.withValues(alpha: 0.75),
                    ),
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(18),
                        bottomRight: Radius.circular(18),
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: imageHeight,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              imageAsset,
                              fit: BoxFit.cover,
                              alignment: Alignment.bottomCenter,
                              filterQuality: FilterQuality.high,
                              errorBuilder: (_, __, ___) => Container(
                                color: AppColors.surfaceVariant,
                              ),
                            ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.06),
                                    Colors.transparent,
                                  ],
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
            ),
          ),
        );
      },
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
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.outline),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 12,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          /// SizedBox.
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.2,
            ),
            maxLines: 2,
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
    final rating = doctor.adminRating;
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
                        if (rating != null) ...[
                          const SizedBox(width: 8),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(5, (i) {
                              final star = i + 1;
                              final selected = rating >= star;
                              return Icon(
                                selected ? Icons.star : Icons.star_border,
                                size: 14,
                                color: selected ? Colors.amber : Colors.grey,
                              );
                            }),
                          ),
                        ],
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
                    if (doctor.yearsOfExperience > 0)
                      Row(
                        children: [
                          const Icon(Icons.work_outline,
                              size: 14, color: AppColors.textTertiary),
                          const SizedBox(width: 4),
                          Text(
                            '${doctor.yearsOfExperience} yrs exp',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textTertiary,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(width: 10),
                          const Icon(Icons.location_on_outlined,
                              size: 14, color: AppColors.textTertiary),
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
                      )
                    else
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
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primary.withOpacity(0.86),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.14),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Best Offer',
              style: textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            /// SizedBox.
            const SizedBox(height: 4),
            Text(
              'Explore deals & offers for your health',
              style: textTheme.bodySmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.92),
                fontWeight: FontWeight.w600,
                height: 1.25,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            /// SizedBox.
            const SizedBox(height: 14),
            SizedBox(
              height: 160,
              child: PageView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: 2,
                itemBuilder: (context, index) {
                  /// _OfferCard.
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: _OfferCard(
                      imageAsset: index.isEven
                          ? 'assets/images/image2sl.png'
                          : 'assets/images/image3sl.png',
                      onTap: onTap,
                    ),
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
    final screenW = MediaQuery.of(context).size.width;
    final cardW = (screenW * 0.74).clamp(220.0, 280.0).toDouble();
    /// InkWell.
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        width: cardW,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.outline.withOpacity(0.25),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Book your\nappointment',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                        height: 1.12,
                        letterSpacing: 0.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    /// SizedBox.
                    const SizedBox(height: 6),
                    Text(
                      'Advanced facilities with\nhi-tech equipment',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    /// Spacer.
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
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
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              /// SizedBox.
              const SizedBox(width: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: 96,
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
