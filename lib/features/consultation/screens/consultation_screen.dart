import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/appointment_model.dart';
import '../../../models/doctor_model.dart';
import '../../../providers/consultation_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../data/mock/mock_doctors.dart'; // kSpecializations list
import '../../shared/widgets/app_button.dart';
import '../../home/widgets/appointment_card.dart';
import '../widgets/doctor_card.dart';
import 'doctor_detail_screen.dart';

/// Consultation tab — doctor search, filter, and upcoming appointments
class ConsultationScreen extends StatefulWidget {
  const ConsultationScreen({super.key});

  @override
  State<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends State<ConsultationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ConsultationProvider>().loadDoctors();
      final user = context.read<AuthProvider>().currentUser;
      if (user != null) {
        context.read<ConsultationProvider>().loadAppointments(user.id);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final consultation = context.watch<ConsultationProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.consultTitle),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Find Doctors'),
            Tab(text: 'My Appointments'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _DoctorSearchTab(
            consultation: consultation,
            searchCtrl: _searchCtrl,
          ),
          _AppointmentsTab(
            appointments: consultation.appointments,
          ),
        ],
      ),
    );
  }
}

// ── Doctor Search Tab ────────────────────────────────────────────

class _DoctorSearchTab extends StatelessWidget {
  final ConsultationProvider consultation;
  final TextEditingController searchCtrl;

  const _DoctorSearchTab({
    required this.consultation,
    required this.searchCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Search & Filter ────────────────────────────────
        Padding(
          padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
          child: Column(
            children: [
              // ── Search Bar ──────────────────────────────
              TextField(
                controller: searchCtrl,
                onChanged: consultation.searchDoctors,
                decoration: InputDecoration(
                  hintText: 'Search by name or specialty...',
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: AppColors.textTertiary),
                  suffixIcon: searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded,
                              color: AppColors.textTertiary),
                          onPressed: () {
                            searchCtrl.clear();
                            consultation.searchDoctors('');
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: AppDimensions.spaceMD),

              // ── Specialization chips ─────────────────────
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: kSpecializations.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: AppDimensions.spaceSM),
                  itemBuilder: (_, i) {
                    final spec = kSpecializations[i];
                    final isActive =
                        spec == consultation.selectedSpecialization;
                    return GestureDetector(
                      onTap: () =>
                          consultation.filterBySpecialization(spec),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.primary
                              : AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(
                              AppDimensions.radiusFull),
                          border: Border.all(
                            color: isActive
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Text(
                          spec,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isActive
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isActive
                                ? AppColors.white
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppDimensions.spaceSM),

              // ── Available Now toggle ─────────────────────
              Row(
                children: [
                  Text(
                    '${consultation.doctors.length} doctors found',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textTertiary,
                        ),
                  ),
                  const Spacer(),
                  const Text('Available Now',
                      style: TextStyle(
                          fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(width: 6),
                  Switch(
                    value: consultation.showOnlyAvailable,
                    onChanged: (_) =>
                        consultation.toggleAvailableFilter(),
                  ),
                ],
              ),
            ],
          ),
        ),

        // ── Doctor List ────────────────────────────────────
        Expanded(
          child: consultation.isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.primary))
              : consultation.doctors.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('😕',
                              style: TextStyle(fontSize: 48)),
                          SizedBox(height: 16),
                          Text('No doctors found',
                              style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 16)),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.screenPaddingH,
                        vertical: AppDimensions.spaceXS,
                      ),
                      physics: const BouncingScrollPhysics(),
                      itemCount: consultation.doctors.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppDimensions.spaceMD),
                      itemBuilder: (ctx, i) {
                        final doctor = consultation.doctors[i];
                        return DoctorCard(
                          doctor: doctor,
                          onTap: () {
                            consultation.selectDoctor(doctor);
                            Navigator.push(
                              ctx,
                              MaterialPageRoute(
                                builder: (_) =>
                                    DoctorDetailScreen(doctor: doctor),
                              ),
                            );
                          },
                        ).animate(
                          delay: Duration(milliseconds: 50 * i),
                        ).fadeIn().slideY(begin: 0.1, end: 0);
                      },
                    ),
        ),
      ],
    );
  }
}

// ── Appointments Tab ─────────────────────────────────────────────

class _AppointmentsTab extends StatelessWidget {
  final List<AppointmentModel> appointments;

  const _AppointmentsTab({required this.appointments});

  @override
  Widget build(BuildContext context) {
    if (appointments.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('📅', style: TextStyle(fontSize: 56)),
            SizedBox(height: 16),
            Text('No appointments yet',
                style: TextStyle(fontSize: 18, color: AppColors.textPrimary)),
            SizedBox(height: 8),
            Text('Book your first consultation above',
                style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
      physics: const BouncingScrollPhysics(),
      itemCount: appointments.length,
      separatorBuilder: (_, __) =>
          const SizedBox(height: AppDimensions.spaceMD),
      itemBuilder: (ctx, i) => AppointmentCard(
        appointment: appointments[i],
        isCompact: true,
      ).animate(delay: Duration(milliseconds: 50 * i)).fadeIn(),
    );
  }
}
