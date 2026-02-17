// appointment_tile.dart
// - Appointment tile widget
// - Appointment information display
// - Tile styling
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tpex_healthcare/core/constants/app_colors.dart';
import 'package:tpex_healthcare/domain/entities/appointment_entity.dart';

/// AppointmentTile.
class AppointmentTile extends StatelessWidget {
  final AppointmentEntity appointment;
  final VoidCallback? onCancel;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  /// AppointmentTile.
  const AppointmentTile({
    super.key,
    required this.appointment,
    this.onCancel,
    this.onDelete,
    this.onTap,
  });

  TimeOfDay? _parseTimeSlot(String value) {
    final v = value.trim();
    if (v.isEmpty) return null;

    final twelve = RegExp(r'^(\d{1,2}):(\d{2})\s*([AaPp][Mm])$').firstMatch(v);
    if (twelve != null) {
      var hh = int.tryParse(twelve.group(1)!);
      final mm = int.tryParse(twelve.group(2)!);
      final ap = twelve.group(3)!.toUpperCase();
      if (hh == null || mm == null) return null;
      if (hh < 1 || hh > 12 || mm < 0 || mm > 59) return null;
      if (hh == 12) hh = 0;
      if (ap == 'PM') hh += 12;
      return TimeOfDay(hour: hh, minute: mm);
    }

    final twentyFour = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(v);
    if (twentyFour != null) {
      final hh = int.tryParse(twentyFour.group(1)!);
      final mm = int.tryParse(twentyFour.group(2)!);
      if (hh == null || mm == null) return null;
      if (hh < 0 || hh > 23 || mm < 0 || mm > 59) return null;
      return TimeOfDay(hour: hh, minute: mm);
    }

    return null;
  }

  DateTime? _appointmentStartLocal(DateTime dateTime, String timeSlot) {
    final t = _parseTimeSlot(timeSlot);
    if (t == null) return null;
    return DateTime(dateTime.year, dateTime.month, dateTime.day, t.hour, t.minute);
  }

  @override
  /// build.
  Widget build(BuildContext context) {
    final start = _appointmentStartLocal(appointment.dateTime, appointment.timeSlot);
    final isPast = start != null
        ? !DateTime.now().isBefore(start)
        : appointment.dateTime.isBefore(DateTime.now());
    final statusColor = _getStatusColor(appointment.status);
    final textTheme = Theme.of(context).textTheme;

    /// Card.
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                statusColor.withValues(alpha: 0.04),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with Doctor Info
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Doctor Image
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: appointment.doctor.photoUrl.startsWith('assets/')
                            ? Image.asset(
                                appointment.doctor.photoUrl,
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  /// Container.
                                  return Container(
                                    width: 70,
                                    height: 70,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.primary,
                                          AppColors.primaryDark.withValues(alpha: 0.8),
                                        ],
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.person,
                                      size: 35,
                                      color: Colors.white,
                                    ),
                                  );
                                },
                              )
                            : Image.network(
                                appointment.doctor.photoUrl,
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  /// Container.
                                  return Container(
                                    width: 70,
                                    height: 70,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.primary,
                                          AppColors.primaryDark.withValues(alpha: 0.8),
                                        ],
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.person,
                                      size: 35,
                                      color: Colors.white,
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                    /// SizedBox.
                    const SizedBox(width: 14),
                    // Doctor Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appointment.doctor.name,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          /// SizedBox.
                          const SizedBox(height: 4),
                          Text(
                            appointment.doctor.specialty,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Status Badge
                    _StatusChip(color: statusColor, status: appointment.status),
                  ],
                ),
                /// SizedBox.
                const SizedBox(height: 20),
                Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.grey[300]!,
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                /// SizedBox.
                const SizedBox(height: 16),
                // Appointment Details
                _buildDetailRow(
                  icon: Icons.calendar_today,
                  text: DateFormat('EEEE, MMMM d, y').format(appointment.dateTime),
                ),
                /// SizedBox.
                const SizedBox(height: 12),
                _buildDetailRow(
                  icon: Icons.access_time,
                  text: appointment.timeSlot,
                ),
                /// SizedBox.
                const SizedBox(height: 12),
                _buildDetailRow(
                  icon: Icons.location_on,
                  text: appointment.doctor.location,
                ),
                if (appointment.paymentMethod != null) ...[
                  /// SizedBox.
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    icon: Icons.payment,
                    text:
                        '${appointment.paymentMethod} • ${appointment.paymentStatus.toUpperCase()}',
                  ),
                ],
                /// SizedBox.
                const SizedBox(height: 16),
                // Fee and Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '₹${appointment.fee}',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    // Action Buttons
                    Row(
                      children: [
                        if (!isPast && appointment.status == 'confirmed')
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.orange[300]!),
                            ),
                            child: TextButton.icon(
                              onPressed: onCancel,
                              icon: const Icon(
                                Icons.cancel_outlined,
                                size: 18,
                              ),
                              label: const Text('Cancel'),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.orange[700],
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                            ),
                          ),
                        /// SizedBox.
                        const SizedBox(width: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: IconButton(
                            onPressed: onDelete,
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                              size: 22,
                            ),
                            tooltip: 'Delete',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// _buildDetailRow.
  Widget _buildDetailRow({
    required IconData icon,
    required String text,
  }) {
    /// Row.
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 16,
            color: AppColors.primary,
          ),
        ),
        /// SizedBox.
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// _getStatusColor.
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return AppColors.success;
      case 'cancelled':
        return AppColors.warning;
      case 'completed':
        return AppColors.secondary;
      default:
        return AppColors.textSecondary;
    }
  }
}

/// _StatusChip.
class _StatusChip extends StatelessWidget {
  final Color color;
  final String status;

  /// _StatusChip.
  const _StatusChip({
    required this.color,
    required this.status,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    /// Container.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Text(
        status.toUpperCase(),
        style: textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
