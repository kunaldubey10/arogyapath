import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../home/screens/home_screen.dart';
import '../consultation/screens/consultation_screen.dart';
import '../medicines/screens/medicines_screen.dart';
import '../health_records/screens/health_records_screen.dart';
import '../profile/screens/profile_screen.dart';

/// Main scaffold with animated bottom navigation bar.
/// Preserves scroll state via IndexedStack.
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation>
    with TickerProviderStateMixin {
  int _currentIndex = 0;

  // Tab definitions — each with icon, label, and screen
  static const List<_NavItem> _navItems = [
    _NavItem(
        icon: Icons.home_rounded,
        activeIcon: Icons.home_rounded,
        label: AppStrings.navHome),
    _NavItem(
        icon: Icons.video_call_outlined,
        activeIcon: Icons.video_call_rounded,
        label: AppStrings.navConsult),
    _NavItem(
        icon: Icons.medication_outlined,
        activeIcon: Icons.medication_rounded,
        label: AppStrings.navMedicines),
    _NavItem(
        icon: Icons.folder_outlined,
        activeIcon: Icons.folder_rounded,
        label: AppStrings.navRecords),
    _NavItem(
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: AppStrings.navProfile),
  ];

  final List<Widget> _screens = const [
    HomeScreen(),
    ConsultationScreen(),
    MedicinesScreen(),
    HealthRecordsScreen(),
    ProfileScreen(),
  ];

  void _onNavTap(int index) {
    if (index == _currentIndex) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _AnimatedBottomNav(
        currentIndex: _currentIndex,
        items: _navItems,
        onTap: _onNavTap,
      ),
    );
  }
}

/// Custom animated bottom navigation bar with ink splash + indicator
class _AnimatedBottomNav extends StatelessWidget {
  final int currentIndex;
  final List<_NavItem> items;
  final ValueChanged<int> onTap;

  const _AnimatedBottomNav({
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppDimensions.bottomNavHeight,
          child: Row(
            children: List.generate(
              items.length,
              (i) => Expanded(
                child: _NavTab(
                  item: items[i],
                  isSelected: i == currentIndex,
                  onTap: () => onTap(i),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatefulWidget {
  final _NavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavTab({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_NavTab> createState() => _NavTabState();
}

class _NavTabState extends State<_NavTab>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnim = Tween<double>(begin: 1, end: 1.2).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutBack),
    );
  }

  @override
  void didUpdateWidget(_NavTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      _animCtrl.forward().then((_) => _animCtrl.reverse());
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ── Indicator pill ──────────────────────────────
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: widget.isSelected ? 34 : 0,
            width: widget.isSelected ? 60 : 0,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
            ),
          ),
          const SizedBox(height: 0),

          // ── Icon ────────────────────────────────────────
          Stack(
            alignment: Alignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 48,
                height: 34,
                decoration: BoxDecoration(
                  color: widget.isSelected
                      ? AppColors.primarySurface
                      : Colors.transparent,
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusFull),
                ),
              ),
              ScaleTransition(
                scale: _scaleAnim,
                child: Icon(
                  widget.isSelected
                      ? widget.item.activeIcon
                      : widget.item.icon,
                  size: AppDimensions.iconMD,
                  color: widget.isSelected
                      ? AppColors.primary
                      : AppColors.textTertiary,
                ),
              ),
            ],
          ),

          // ── Label ────────────────────────────────────────
          const SizedBox(height: AppDimensions.spaceXXS),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              fontSize: 10,
              fontWeight: widget.isSelected
                  ? FontWeight.w700
                  : FontWeight.w400,
              color: widget.isSelected
                  ? AppColors.primary
                  : AppColors.textTertiary,
            ),
            child: Text(widget.item.label),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
