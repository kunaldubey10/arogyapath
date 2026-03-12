import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../models/health_record_model.dart';

/// Timeline-styled tile for a single health record
class RecordTimelineTile extends StatelessWidget {
  final HealthRecord record;
  final bool isFirst;
  final bool isLast;
  final VoidCallback? onTap;

  const RecordTimelineTile({
    super.key,
    required this.record,
    this.isFirst = false,
    this.isLast = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Timeline line + dot ─────────────────────────
          SizedBox(
            width: 40,
            child: Column(
              children: [
                // Top line
                if (!isFirst)
                  Container(
                    width: 2,
                    height: 20,
                    color: AppColors.border,
                  ),
                // Dot
                Container(
                  width: 14,
                  height: 14,
                  margin: EdgeInsets.only(top: isFirst ? 20 : 0),
                  decoration: BoxDecoration(
                    color: _typeColor(record.type),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                          color: _typeColor(record.type).withOpacity(0.3),
                          blurRadius: 6,
                          spreadRadius: 1)
                    ],
                  ),
                ),
                // Bottom line
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: AppColors.border),
                  ),
              ],
            ),
          ),

          // ── Card content ────────────────────────────────
          Expanded(
            child: GestureDetector(
              onTap: onTap,
              child: Container(
                margin: const EdgeInsets.only(
                  bottom: AppDimensions.spaceMD,
                  top: 14,
                ),
                padding: const EdgeInsets.all(AppDimensions.spaceMD),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Type badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                              color: _typeColor(record.type).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(
                                AppDimensions.radiusFull),
                          ),
                          child: Text(
                            record.typeLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: _typeColor(record.type),
                            ),
                          ),
                        ),
                        const Spacer(),
                        // Sync status
                        _SyncBadge(status: record.syncStatus),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      record.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (record.doctorName != null)
                      Text(
                        record.doctorName!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    if (record.hospitalName != null)
                      Text(
                        record.hospitalName!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded,
                            size: 12, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Text(
                          record.displayDate,
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textTertiary),
                        ),
                        const Spacer(),
                        const Icon(Icons.chevron_right_rounded,
                            size: 16, color: AppColors.textTertiary),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _typeColor(HealthRecordType type) {
    switch (type) {
      case HealthRecordType.prescription:
        return AppColors.primary;
      case HealthRecordType.labReport:
        return const Color(0xFF8B5CF6);
      case HealthRecordType.vaccination:
        return AppColors.success;
      case HealthRecordType.doctorNote:
        return AppColors.accent;
      case HealthRecordType.medicalHistory:
        return const Color(0xFF059669);
      case HealthRecordType.xRay:
        return const Color(0xFF374151);
      case HealthRecordType.scan:
        return const Color(0xFF0891B2);
      case HealthRecordType.other:
        return AppColors.textTertiary;
    }
  }
}

/// Sync status icon badge
class _SyncBadge extends StatelessWidget {
  final SyncStatus status;

  const _SyncBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case SyncStatus.synced:
        return const Icon(Icons.cloud_done_rounded,
            size: 16, color: AppColors.success);
      case SyncStatus.pending:
        return const Icon(Icons.cloud_upload_rounded,
            size: 16, color: AppColors.accent);
      case SyncStatus.failed:
        return const Icon(Icons.cloud_off_rounded,
            size: 16, color: AppColors.error);
    }
  }
}
