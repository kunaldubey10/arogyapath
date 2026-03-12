import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../models/appointment_model.dart';

/// Card displaying an upcoming appointment with doctor info and action buttons.
class AppointmentCard extends StatelessWidget {
  final AppointmentModel appointment;
  final bool isCompact;

  const AppointmentCard({
    super.key,
    required this.appointment,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(appointment.status);

    if (isCompact) return _buildCompact(context, statusColor);
    return _buildHorizontal(context, statusColor);
  }

  Widget _buildHorizontal(BuildContext context, Color statusColor) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(AppDimensions.spaceLG),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Doctor + Status ──────────────────────────────
          Row(
            children: [
              _DoctorAvatar(name: appointment.doctorName, size: 38),
              const SizedBox(width: AppDimensions.spaceSM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment.doctorName,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.textPrimary,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      appointment.doctorSpecialization,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textTertiary,
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceMD),

          // ── Date/Time + Type ──────────────────────────────
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded,
                  size: 13, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Text(
                '${appointment.displayDate} • ${appointment.displayTime}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceXS),
          Row(
            children: [
              const Icon(Icons.videocam_rounded,
                  size: 13, color: AppColors.primary),
              const SizedBox(width: 4),
              Text(
                appointment.consultationTypeLabel,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const Spacer(),
              Text(
                '₹${appointment.fee.toInt()}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompact(BuildContext context, Color statusColor) {
    return Container(
      margin:
          const EdgeInsets.symmetric(vertical: AppDimensions.spaceXS),
      padding: const EdgeInsets.all(AppDimensions.spaceLG),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _DoctorAvatar(name: appointment.doctorName, size: 44),
          const SizedBox(width: AppDimensions.spaceMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(appointment.doctorName,
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(appointment.doctorSpecialization,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.textTertiary)),
                const SizedBox(height: AppDimensions.spaceXS),
                Text(
                  '${appointment.displayDate} • ${appointment.displayTime}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                ),
                child: Text(
                  appointment.statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text('₹${appointment.fee.toInt()}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                      fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }

  Color _statusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.upcoming:
        return AppColors.primary;
      case AppointmentStatus.inProgress:
        return AppColors.success;
      case AppointmentStatus.completed:
        return AppColors.textTertiary;
      case AppointmentStatus.cancelled:
        return AppColors.error;
      case AppointmentStatus.rescheduled:
        return AppColors.warning;
    }
  }
}

/// Circular avatar with name initials fallback
class _DoctorAvatar extends StatelessWidget {
  final String name;
  final double size;
  final String? imageUrl;

  const _DoctorAvatar({required this.name, required this.size, this.imageUrl});

  String get _initials {
    final parts = name.replaceAll('Dr. ', '').trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}';
    return parts[0].substring(0, 2).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border),
      ),
      child: imageUrl != null
          ? ClipOval(
              child: Image.network(imageUrl!,
                  fit: BoxFit.cover, errorBuilder: (_, __, ___) => _initials_widget()))
          : _initials_widget(),
    );
  }

  Widget _initials_widget() {
    return Center(
      child: Text(
        _initials,
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.3,
        ),
      ),
    );
  }
}
