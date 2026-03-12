import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';

/// Shows a compact banner when device is offline.
/// Listens to connectivity stream and auto-dismisses when online.
class ConnectivityBanner extends StatelessWidget {
  const ConnectivityBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ConnectivityResult>>(
      stream: Connectivity().onConnectivityChanged,
      builder: (context, snapshot) {
        final results = snapshot.data ?? [ConnectivityResult.wifi];
        final isOffline = results.contains(ConnectivityResult.none);

        if (!isOffline) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.symmetric(
              vertical: AppDimensions.spaceSM),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spaceLG,
            vertical: AppDimensions.spaceSM,
          ),
          decoration: BoxDecoration(
            color: AppColors.warningSurface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
            border: Border.all(color: AppColors.warning.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.wifi_off_rounded,
                  color: AppColors.warning, size: 18),
              const SizedBox(width: AppDimensions.spaceSM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppStrings.noInternet,
                      style: const TextStyle(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      AppStrings.noInternetSubtitle,
                      style: TextStyle(
                        color: AppColors.warning.withOpacity(0.8),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Persistent offline indicator for feature screens (compact top banner)
class OfflineTopBanner extends StatefulWidget {
  const OfflineTopBanner({super.key});

  @override
  State<OfflineTopBanner> createState() => _OfflineTopBannerState();
}

class _OfflineTopBannerState extends State<OfflineTopBanner>
    with SingleTickerProviderStateMixin {
  bool _isOffline = false;
  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    Connectivity().onConnectivityChanged.listen((results) {
      final offline = results.contains(ConnectivityResult.none);
      if (offline != _isOffline) {
        setState(() => _isOffline = offline);
        if (offline) {
          _anim.forward();
        } else {
          _anim.reverse();
        }
      }
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isOffline) return const SizedBox.shrink();

    return SizeTransition(
      sizeFactor: _anim,
      child: Container(
        width: double.infinity,
        color: AppColors.warning,
        padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.spaceXS,
            horizontal: AppDimensions.spaceLG),
        child: Row(
          children: [
            const Icon(Icons.wifi_off, color: Colors.white, size: 14),
            const SizedBox(width: AppDimensions.spaceXS),
            Text(
              'Offline — showing cached data',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
