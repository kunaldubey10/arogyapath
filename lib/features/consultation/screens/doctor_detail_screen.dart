import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../models/doctor_model.dart';
import '../../../providers/consultation_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../shared/widgets/app_button.dart';
import 'appointment_booking_screen.dart';

/// Detailed doctor profile with slot selection
class DoctorDetailScreen extends StatefulWidget {
  final DoctorModel doctor;

  const DoctorDetailScreen({super.key, required this.doctor});

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  TimeSlot? _selectedSlot;

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Hero App Bar ─────────────────────────────────
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: _DoctorHeroHeader(doctor: doctor),
            ),
          ),

          // ── Body ─────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.screenPaddingH),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppDimensions.spaceLG),
                  // ── About ──────────────────────────────────
                  _SectionTitle('About Dr. ${doctor.name.split(' ').last}'),
                  const SizedBox(height: AppDimensions.spaceSM),
                  Text(
                    doctor.about,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: AppColors.textSecondary, height: 1.6),
                  ),

                  const SizedBox(height: AppDimensions.spaceLG),
                  // ── Stats cards ────────────────────────────
                  Row(
                    children: [
                      _InfoStatCard(
                          icon: Icons.star_rounded,
                          value: doctor.rating.toStringAsFixed(1),
                          label: 'Rating',
                          color: const Color(0xFFF59E0B)),
                      const SizedBox(width: AppDimensions.spaceSM),
                      _InfoStatCard(
                          icon: Icons.people_rounded,
                          value: '1.2k+',
                          label: 'Patients',
                          color: AppColors.primary),
                      const SizedBox(width: AppDimensions.spaceSM),
                      _InfoStatCard(
                          icon: Icons.work_rounded,
                          value: '${doctor.experienceYears}yr',
                          label: 'Experience',
                          color: AppColors.accent),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.spaceLG),
                  // ── Languages ──────────────────────────────
                  _SectionTitle('Languages'),
                  const SizedBox(height: AppDimensions.spaceSM),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: doctor.languages
                        .map((l) => AppChip(label: l, isSelected: false))
                        .toList(),
                  ),

                  const SizedBox(height: AppDimensions.spaceLG),
                  // ── Available Slots ────────────────────────
                  _SectionTitle('Available Slots'),
                  const SizedBox(height: AppDimensions.spaceSM),
                  if (doctor.availableSlots.isEmpty)
                    const Text(
                      'No slots available today. Please check back tomorrow.',
                      style: TextStyle(color: AppColors.textTertiary),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: doctor.availableSlots.map((slot) {
                        final isSelected = _selectedSlot == slot;
                        return GestureDetector(
                          onTap: slot.isBooked
                              ? null
                              : () => setState(() => _selectedSlot = slot),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: slot.isBooked
                                  ? AppColors.surfaceVariant
                                  : isSelected
                                      ? AppColors.primary
                                      : AppColors.white,
                              borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusMD),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                            ),
                            child: Text(
                              slot.displayTime,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: slot.isBooked
                                    ? AppColors.textTertiary
                                    : isSelected
                                        ? AppColors.white
                                        : AppColors.textPrimary,
                                decoration: slot.isBooked
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: 100), // bottom padding for button
                ],
              ).animate().fadeIn(duration: 400.ms),
            ),
          ),
        ],
      ),
      // ── Sticky booking button ──────────────────────────────
      bottomNavigationBar: _BookingBar(
        doctor: doctor,
        selectedSlot: _selectedSlot,
        onBook: () {
          if (_selectedSlot == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Please select an available time slot')),
            );
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AppointmentBookingScreen(
                doctor: doctor,
                slot: _selectedSlot!,
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Hero Header ──────────────────────────────────────────────────

class _DoctorHeroHeader extends StatelessWidget {
  final DoctorModel doctor;

  const _DoctorHeroHeader({required this.doctor});

  String get _initials {
    final parts = doctor.name.trim().split(' ');
    return parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'
        : parts[0][0];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceLG),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Avatar
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white.withOpacity(0.2),
                  border:
                      Border.all(color: AppColors.white.withOpacity(0.5), width: 2),
                ),
                child: Center(
                  child: Text(
                    _initials.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 28,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                doctor.name,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${doctor.specialization} • ${doctor.qualification}',
                style: TextStyle(
                    color: AppColors.white.withOpacity(0.85), fontSize: 13),
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: doctor.isAvailableNow
                      ? AppColors.success
                      : AppColors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                ),
                child: Text(
                  doctor.isAvailableNow
                      ? '● Available Now'
                      : '● Currently Offline',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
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

// ── Section Title ────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(title,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w700));
  }
}

// ── Stat Card ────────────────────────────────────────────────────

class _InfoStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _InfoStatCard(
      {required this.icon,
      required this.value,
      required this.label,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: color,
                    fontSize: 16)),
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }
}

// ── Booking Bottom Bar ───────────────────────────────────────────

class _BookingBar extends StatelessWidget {
  final DoctorModel doctor;
  final TimeSlot? selectedSlot;
  final VoidCallback onBook;

  const _BookingBar({
    required this.doctor,
    required this.selectedSlot,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppDimensions.screenPaddingH,
        AppDimensions.spaceMD,
        AppDimensions.screenPaddingH,
        AppDimensions.spaceMD + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
              color: AppColors.shadowColor,
              blurRadius: 16,
              offset: const Offset(0, -4))
        ],
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(doctor.displayFee,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary)),
              const Text('Consultation fee',
                  style:
                      TextStyle(fontSize: 12, color: AppColors.textTertiary)),
            ],
          ),
          const SizedBox(width: AppDimensions.spaceMD),
          Expanded(
            child: AppButton(
              label: selectedSlot != null
                  ? 'Book at ${selectedSlot!.displayTime}'
                  : 'Select a Slot',
              onPressed: selectedSlot != null ? onBook : null,
            ),
          ),
        ],
      ),
    );
  }
}
