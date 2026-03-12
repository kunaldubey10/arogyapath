import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/appointment_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/consultation_provider.dart';
import '../../../providers/medicine_provider.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/connectivity_banner.dart';
import '../widgets/appointment_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/health_tip_card.dart';
import '../widgets/nearby_pharmacy_card.dart';
import '../../symptom_checker/screens/symptom_checker_screen.dart';
import '../../consultation/screens/consultation_screen.dart';
import '../../medicines/screens/medicines_screen.dart';
import '../../health_records/screens/health_records_screen.dart';

/// Home screen — the main dashboard of ArogyaPath.
/// Displays upcoming appointments, quick actions, symptom checker entry,
/// nearby pharmacies, and health reminders.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load data after first frame to avoid blocking UI
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.currentUser != null) {
        context.read<ConsultationProvider>().loadAppointments(auth.currentUser!.id);
        context.read<MedicineProvider>().initialize();
      }
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return AppStrings.homeGreetingMorning;
    if (hour < 17) return AppStrings.homeGreetingAfternoon;
    return AppStrings.homeGreetingEvening;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final consultation = context.watch<ConsultationProvider>();
    final medicine = context.watch<MedicineProvider>();
    final user = auth.currentUser;
    final firstName = user?.name.split(' ').first ?? 'Friend';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── App Bar ──────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 160,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.primary,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryHeroGradient,
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.screenPaddingH,
                      vertical: AppDimensions.spaceLG,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${_getGreeting()}, 👋',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color:
                                              Colors.white.withOpacity(0.85),
                                        ),
                                  ),
                                  Text(
                                    firstName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          color: AppColors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            // ── Emergency FAB ───────────────
                            _EmergencyButton(),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_none_rounded,
                    color: AppColors.white),
                onPressed: () {},
              ),
              const SizedBox(width: AppDimensions.spaceSM),
            ],
            title: const Text(
              AppStrings.appName,
              style: TextStyle(color: AppColors.white),
            ),
          ),

          // ── Content ──────────────────────────────────────────
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Offline Banner ────────────────────────
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppDimensions.screenPaddingH,
                    vertical: AppDimensions.spaceSM,
                  ),
                  child: OfflineTopBanner(),
                ),

                // ── Symptom Check Banner ──────────────────
                _SymptomCheckBanner()
                    .animate()
                    .fadeIn(delay: 100.ms)
                    .slideY(begin: 0.1, end: 0),

                const SizedBox(height: AppDimensions.spaceXXL),

                // ── Upcoming Appointments ─────────────────
                if (consultation.upcomingAppointments.isNotEmpty) ...[
                  SectionHeader(
                    title: AppStrings.homeUpcomingAppointments,
                    onViewAll: () {},
                  ),
                  const SizedBox(height: AppDimensions.spaceMD),
                  SizedBox(
                    height: 148,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.screenPaddingH),
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount:
                          consultation.upcomingAppointments.length.clamp(0, 5),
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: AppDimensions.spaceMD),
                      itemBuilder: (ctx, i) => AppointmentCard(
                        appointment: consultation.upcomingAppointments[i],
                      ).animate(delay: Duration(milliseconds: 50 * i))
                          .fadeIn()
                          .slideX(begin: 0.15, end: 0),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceXXL),
                ],

                // ── Quick Actions ─────────────────────────
                SectionHeader(title: AppStrings.homeQuickActions),
                const SizedBox(height: AppDimensions.spaceMD),
                const _QuickActionsGrid(),

                const SizedBox(height: AppDimensions.spaceXXL),

                // ── Nearby Pharmacies ─────────────────────
                SectionHeader(
                  title: AppStrings.homeNearbyPharmacies,
                  onViewAll: () {},
                ),
                const SizedBox(height: AppDimensions.spaceMD),
                SizedBox(
                  height: 130,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.screenPaddingH),
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: medicine.pharmacies.length.clamp(0, 4),
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppDimensions.spaceMD),
                    itemBuilder: (ctx, i) =>
                        NearbyPharmacyCard(pharmacy: medicine.pharmacies[i])
                            .animate(
                                delay: Duration(milliseconds: 50 * i))
                            .fadeIn()
                            .slideX(begin: 0.1, end: 0),
                  ),
                ),

                const SizedBox(height: AppDimensions.spaceXXL),

                // ── Health Tips ───────────────────────────
                SectionHeader(title: AppStrings.homeHealthReminders),
                const SizedBox(height: AppDimensions.spaceMD),
                const _HealthTipsSection(),

                const SizedBox(height: AppDimensions.space4XL),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Emergency Button ─────────────────────────────────────────────

class _EmergencyButton extends StatefulWidget {
  @override
  State<_EmergencyButton> createState() => _EmergencyButtonState();
}

class _EmergencyButtonState extends State<_EmergencyButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _callEmergency() {
    HapticFeedback.heavyImpact();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Emergency Contacts'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            _EmergencyTile(name: 'Ambulance', number: '108', icon: '🚑'),
            SizedBox(height: 12),
            _EmergencyTile(name: 'Police', number: '100', icon: '👮'),
            SizedBox(height: 12),
            _EmergencyTile(name: 'Fire Brigade', number: '101', icon: '🚒'),
            SizedBox(height: 12),
            _EmergencyTile(name: 'NDMA Helpline', number: '1078', icon: '🆘'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, child) {
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.error
                    .withOpacity(0.3 + 0.2 * _pulse.value),
                blurRadius: 16 + 8 * _pulse.value,
                spreadRadius: 2 * _pulse.value,
              ),
            ],
          ),
          child: child,
        );
      },
      child: GestureDetector(
        onTap: _callEmergency,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.error,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: const Center(
            child: Text('🆘', style: TextStyle(fontSize: 20)),
          ),
        ),
      ),
    );
  }
}

class _EmergencyTile extends StatelessWidget {
  final String name;
  final String number;
  final String icon;

  const _EmergencyTile(
      {required this.name, required this.number, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.errorSurface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                Text(number,
                    style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 16,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(Icons.call_rounded,
                color: AppColors.error, size: 22),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

// ── Symptom Check Banner ─────────────────────────────────────────

class _SymptomCheckBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
          horizontal: AppDimensions.screenPaddingH,
          vertical: AppDimensions.spaceLG),
      child: GradientCard(
        colors: const [Color(0xFF0A7EA4), Color(0xFF055F7F)],
        padding: const EdgeInsets.all(AppDimensions.spaceXXL),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SymptomCheckerScreen()),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Not feeling well?',
                    style:
                        Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                  ),
                  const SizedBox(height: AppDimensions.spaceXS),
                  Text(
                    'Check your symptoms using AI',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceMD),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusFull),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Check Now',
                            style: TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13)),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward_rounded,
                            color: AppColors.white, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppDimensions.spaceLG),
            const Text('🩺', style: TextStyle(fontSize: 56)),
          ],
        ),
      ),
    );
  }
}

// ── Quick Actions Grid ───────────────────────────────────────────

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid();

  @override
  Widget build(BuildContext context) {
    // Each action maps to a destination screen
    final actions = [
      _QuickAction(
        'Consult\nDoctor', '👨‍⚕️',
        AppColors.primarySurface, AppColors.primary,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ConsultationScreen())),
      ),
      _QuickAction(
        'Find\nMedicines', '💊',
        AppColors.successSurface, AppColors.success,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MedicinesScreen())),
      ),
      _QuickAction(
        'Health\nRecords', '📋',
        AppColors.accentSurface, AppColors.accent,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HealthRecordsScreen())),
      ),
      _QuickAction(
        'Symptom\nChecker', '🤒',
        const Color(0xFFEEEDFF), const Color(0xFF6C63FF),
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SymptomCheckerScreen())),
      ),
    ];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.screenPaddingH),
      mainAxisSpacing: 0,
      crossAxisSpacing: AppDimensions.spaceSM,
      childAspectRatio: 0.85,
      children: actions
          .asMap()
          .entries
          .map(
            (e) => QuickActionCard(
              label: e.value.label,
              emoji: e.value.emoji,
              backgroundColor: e.value.bgColor,
              iconColor: e.value.iconColor,
              onTap: e.value.onTap,
            ).animate(delay: Duration(milliseconds: 50 * e.key))
                .fadeIn()
                .scaleXY(begin: 0.85, end: 1.0),
          )
          .toList(),
    );
  }
}

class _QuickAction {
  final String label;
  final String emoji;
  final Color bgColor;
  final Color iconColor;
  final VoidCallback onTap;
  const _QuickAction(this.label, this.emoji, this.bgColor, this.iconColor, this.onTap);
}

// ── Health Tips Section ──────────────────────────────────────────

class _HealthTipsSection extends StatelessWidget {
  const _HealthTipsSection();

  static const _tips = [
    _Tip('💧', 'Stay Hydrated',
        'Drink 8 glasses of water daily, especially in summer.'),
    _Tip('😴', 'Sleep Well', '7-8 hours of quality sleep boosts immunity.'),
    _Tip('🥦', 'Eat Vegetables', 'Include seasonal vegetables in every meal.'),
    _Tip('🚶', 'Walk Daily', '30 minutes of walking prevents many diseases.'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.screenPaddingH),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _tips.length,
        separatorBuilder: (_, __) =>
            const SizedBox(width: AppDimensions.spaceMD),
        itemBuilder: (_, i) => HealthTipCard(
          emoji: _tips[i].emoji,
          title: _tips[i].title,
          description: _tips[i].description,
        ),
      ),
    );
  }
}

class _Tip {
  final String emoji;
  final String title;
  final String description;
  const _Tip(this.emoji, this.title, this.description);
}
