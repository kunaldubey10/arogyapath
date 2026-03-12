import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../models/medicine_model.dart';

/// Compact nearby pharmacy card shown in home screen horizontal list
class NearbyPharmacyCard extends StatelessWidget {
  final PharmacyModel pharmacy;

  const NearbyPharmacyCard({super.key, required this.pharmacy});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(AppDimensions.spaceMD),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Icon + Open/Closed ────────────────────────
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.successSurface,
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusMD),
                ),
                child: const Center(
                  child: Text('💊', style: TextStyle(fontSize: 18)),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: pharmacy.isOpen
                      ? AppColors.successSurface
                      : AppColors.errorSurface,
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusFull),
                ),
                child: Text(
                  pharmacy.isOpen ? 'Open' : 'Closed',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color:
                        pharmacy.isOpen ? AppColors.success : AppColors.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceSM),

          // ── Name ─────────────────────────────────────
          Text(
            pharmacy.name,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontSize: 12,
                  color: AppColors.textPrimary,
                ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppDimensions.spaceXXS),

          // ── Distance ─────────────────────────────────
          Row(
            children: [
              const Icon(Icons.location_on_rounded,
                  size: 11, color: AppColors.textTertiary),
              const SizedBox(width: 2),
              Text(
                pharmacy.displayDistance,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textTertiary,
                    ),
              ),
            ],
          ),

          // ── Delivery badge ────────────────────────────
          if (pharmacy.homeDelivery) ...[
            const SizedBox(height: AppDimensions.spaceXS),
            Row(
              children: const [
                Icon(Icons.delivery_dining_rounded,
                    size: 11, color: AppColors.primary),
                SizedBox(width: 2),
                Text(
                  'Delivery Available',
                  style: TextStyle(
                    fontSize: 9,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
