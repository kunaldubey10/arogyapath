import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../models/doctor_model.dart';
import '../../../models/appointment_model.dart';
import '../../../providers/consultation_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../shared/widgets/app_button.dart';

/// Confirmation + booking screen for an appointment
class AppointmentBookingScreen extends StatefulWidget {
  final DoctorModel doctor;
  final TimeSlot slot;

  const AppointmentBookingScreen({
    super.key,
    required this.doctor,
    required this.slot,
  });

  @override
  State<AppointmentBookingScreen> createState() =>
      _AppointmentBookingScreenState();
}

class _AppointmentBookingScreenState
    extends State<AppointmentBookingScreen> {
  ConsultationType _selectedType = ConsultationType.video;
  bool _isBooked = false;
  String? _bookingRef;

  bool get _isVideo => _selectedType == ConsultationType.video;

  Future<void> _confirmBooking() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    final consultation = context.read<ConsultationProvider>();
    // bookAppointment expects doctor, scheduledAt (from slot), type, patientId
    final success = await consultation.bookAppointment(
      doctor: widget.doctor,
      scheduledAt: widget.slot.dateTime,
      type: _selectedType,
      patientId: user.id,
    );
    if (!mounted) return;
    setState(() {
      _isBooked = success;
      // Retrieve the auto-generated booking ref from the provider
      _bookingRef = consultation.lastBookedAppointment?.bookingRef ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isBooked) return _BookingSuccessView(bookingRef: _bookingRef ?? '');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Confirm Appointment')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Doctor Summary ─────────────────────────────
            _DoctorSummaryCard(doctor: widget.doctor),
            const SizedBox(height: AppDimensions.spaceLG),

            // ── Selected Slot ──────────────────────────────
            _DetailRow(
              icon: Icons.schedule_rounded,
              label: 'Date & Time',
              value: widget.slot.displayTime,
            ),
            const SizedBox(height: AppDimensions.spaceLG),

            // ── Consultation Type ──────────────────────────
            Text('Consultation Type',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppDimensions.spaceSM),
            Row(
              children: [
                _TypeCard(
                  icon: Icons.videocam_rounded,
                  label: 'Video Call',
                  description: 'Face-to-face with the doctor',
                  isSelected: _selectedType == ConsultationType.video,
                  onTap: () => setState(
                      () => _selectedType = ConsultationType.video),
                ),
                const SizedBox(width: AppDimensions.spaceMD),
                _TypeCard(
                  icon: Icons.chat_bubble_rounded,
                  label: 'Chat',
                  description: 'Text consultation with doctor',
                  isSelected: _selectedType == ConsultationType.chat,
                  onTap: () =>
                      setState(() => _selectedType = ConsultationType.chat),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceLG),

            // ── Fee breakdown ──────────────────────────────
            _FeeBreakdown(doctor: widget.doctor),
            const SizedBox(height: AppDimensions.spaceLG),

            // ── Note ──────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(AppDimensions.spaceMD),
              decoration: BoxDecoration(
                color: AppColors.infoLight,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
                border: Border.all(color: AppColors.info.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_rounded,
                      color: AppColors.info, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Payment is collected at the start of the session. '
                      'You can cancel up to 30 minutes before the appointment.',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spaceXL),

            // ── Confirm button ─────────────────────────────
            Consumer<ConsultationProvider>(
              builder: (_, cp, __) => AppButton(
                label: 'Confirm Booking',
                onPressed: _confirmBooking,
                isLoading: cp.isLoading,
              ),
            ),
          ],
        ).animate().fadeIn(duration: 400.ms),
      ),
    );
  }
}

// ── Sub-Widgets ─────────────────────────────────────────────────

class _DoctorSummaryCard extends StatelessWidget {
  final DoctorModel doctor;

  const _DoctorSummaryCard({required this.doctor});

  String get _initials {
    final p = doctor.name.split(' ');
    return p.length >= 2 ? '${p[0][0]}${p[1][0]}' : p[0][0];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceMD),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
            ),
            child: Center(
              child: Text(
                _initials.toUpperCase(),
                style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 18),
              ),
            ),
          ),
          const SizedBox(width: AppDimensions.spaceMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(doctor.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
                Text(doctor.specialization,
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500)),
                Text(doctor.qualification,
                    style: const TextStyle(
                        color: AppColors.textTertiary, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textTertiary)),
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 15)),
          ],
        ),
      ],
    );
  }
}

class _TypeCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeCard({
    required this.icon,
    required this.label,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(AppDimensions.spaceMD),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryLight
                : AppColors.white,
            borderRadius:
                BorderRadius.circular(AppDimensions.radiusMD),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textTertiary,
                  size: 28),
              const SizedBox(height: 6),
              Text(label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textPrimary,
                    fontSize: 13,
                  )),
              const SizedBox(height: 4),
              Text(description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.textTertiary)),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeeBreakdown extends StatelessWidget {
  final DoctorModel doctor;

  const _FeeBreakdown({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceMD),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _FeeRow(label: 'Consultation Fee', value: doctor.displayFee),
          const Divider(height: 16, color: AppColors.border),
          const _FeeRow(
              label: 'Platform Fee', value: '₹0', isAccent: false),
          const Divider(height: 16, color: AppColors.border),
          _FeeRow(
              label: 'Total',
              value: doctor.displayFee,
              isBold: true),
        ],
      ),
    );
  }
}

class _FeeRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final bool isAccent;

  const _FeeRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.isAccent = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label,
            style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight:
                    isBold ? FontWeight.w700 : FontWeight.w400)),
        const Spacer(),
        Text(value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
              color: isAccent ? AppColors.textPrimary : AppColors.success,
              fontSize: isBold ? 16 : 14,
            )),
      ],
    );
  }
}

// ── Success View ─────────────────────────────────────────────────

class _BookingSuccessView extends StatelessWidget {
  final String bookingRef;

  const _BookingSuccessView({required this.bookingRef});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.successLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded,
                    color: AppColors.success, size: 56),
              ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
              const SizedBox(height: AppDimensions.spaceLG),
              const Text(
                'Appointment Booked!',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary),
              ),
              const SizedBox(height: AppDimensions.spaceSM),
              Text(
                'Booking Ref: $bookingRef',
                style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              const Text(
                'You will receive a reminder before your appointment.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppDimensions.spaceXL),
              AppButton(
                label: 'Back to Home',
                onPressed: () =>
                    Navigator.of(context).popUntil((r) => r.isFirst),
              ),
            ],
          ).animate().fadeIn(delay: 200.ms),
        ),
      ),
    );
  }
}
