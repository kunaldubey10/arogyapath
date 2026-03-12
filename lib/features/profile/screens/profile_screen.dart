import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/health_record_provider.dart';
import '../../shared/widgets/app_button.dart';

/// User profile — personal info, language, notifications, emergency contacts
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Profile Hero ────────────────────────────────────
          SliverToBoxAdapter(
            child: _ProfileHero(user: user),
          ),

          // ── Settings body ───────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
              child: Column(
                children: [
                  // ── Personal Info ────────────────────────────
                  _SectionCard(
                    title: 'Personal Information',
                    icon: Icons.person_rounded,
                    children: [
                      _InfoTile(
                          label: 'Full Name', value: user.name),
                      _InfoTile(
                          label: 'Mobile', value: '+91 ${user.mobile}'),
                      _InfoTile(label: 'Age', value: '${user.age} years'),
                      _InfoTile(
                          label: 'Blood Group', value: user.bloodGroup ?? 'Not recorded'),
                      _InfoTile(
                          label: 'Location',
                          value: user.locationLabel),
                    ],
                  ).animate().fadeIn(delay: 100.ms),

                  const SizedBox(height: AppDimensions.spaceMD),

                  // ── Health Info ──────────────────────────────
                  _SectionCard(
                    title: 'Health Profile',
                    icon: Icons.favorite_rounded,
                    children: [
                      _InfoTile(
                          label: 'Allergies',
                          value: user.allergies.isEmpty
                              ? 'None reported'
                              : user.allergies.join(', ')),
                      _InfoTile(
                          label: 'Chronic Conditions',
                          value: user.chronicConditions.isEmpty
                              ? 'None'
                              : user.chronicConditions.join(', ')),
                      _InfoTile(
                          label: 'Preferred Language',
                          value: user.language),
                    ],
                  ).animate().fadeIn(delay: 150.ms),

                  const SizedBox(height: AppDimensions.spaceMD),

                  // ── Emergency Contacts ───────────────────────
                  _SectionCard(
                    title: 'Emergency Contacts',
                    icon: Icons.emergency_rounded,
                    actionLabel: 'Add',
                    onAction: () => _showAddContactSheet(context, user),
                    children: user.emergencyContacts.isEmpty
                        ? [
                            const _EmptyTile(
                                label: 'No emergency contacts added'),
                          ]
                        : user.emergencyContacts
                            .map((c) => _ContactTile(contact: c))
                            .toList(),
                  ).animate().fadeIn(delay: 200.ms),

                  const SizedBox(height: AppDimensions.spaceMD),

                  // ── App Settings ─────────────────────────────
                  _SectionCard(
                    title: 'App Settings',
                    icon: Icons.settings_rounded,
                    children: [
                      _SettingsTile(
                        icon: Icons.language_rounded,
                        label: 'Language',
                        value: user.language,
                        onTap: () => _showLanguagePicker(context),
                      ),
                      _SettingsTile(
                        icon: Icons.notifications_rounded,
                        label: 'Notifications',
                        trailing: Switch(
                          value: true,
                          onChanged: (_) {},
                        ),
                        onTap: () {},
                      ),
                      _SettingsTile(
                        icon: Icons.lock_rounded,
                        label: 'Privacy & Security',
                        onTap: () {},
                      ),
                      _SettingsTile(
                        icon: Icons.help_rounded,
                        label: 'Help & Support',
                        onTap: () => _showHelp(context),
                      ),
                      _SettingsTile(
                        icon: Icons.info_rounded,
                        label: 'About Swasth',
                        value: 'v1.0.0',
                        onTap: () {},
                      ),
                    ],
                  ).animate().fadeIn(delay: 250.ms),

                  const SizedBox(height: AppDimensions.spaceMD),

                  // ── Stats Card ───────────────────────────────
                  _StatsCard().animate().fadeIn(delay: 300.ms),

                  const SizedBox(height: AppDimensions.spaceLG),

                  // ── Logout ───────────────────────────────────
                  AppButton(
                    label: AppStrings.profileLogout,
                    leadingIcon: Icons.logout_rounded,
                    onPressed: () => _confirmLogout(context),
                    isOutlined: true,
                  ).animate().fadeIn(delay: 350.ms),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Dialogs & Sheets ──────────────────────────────────────────

  void _showLanguagePicker(BuildContext context) {
    const languages = [
      '🇮🇳 Hindi', '🏴󠁵󠁳󠁥󠁮󠁿 English', '🌾 Marathi', '🌺 Tamil',
      '🌿 Telugu', '💐 Kannada', '🌸 Bengali', '☀️ Gujarati',
    ];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXL)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceLG),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Language',
                style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: AppDimensions.spaceMD),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: languages
                  .map((l) => GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Language set to $l')),
                          );
                        },
                        child: AppChip(label: l, isSelected: l.contains('Hindi')),
                      ))
                  .toList(),
            ),
            const SizedBox(height: AppDimensions.spaceLG),
          ],
        ),
      ),
    );
  }

  void _showHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Help & Support'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('📞 helpline: 1800-XXX-XXXX'),
            SizedBox(height: 8),
            Text('📧 support@swasth.health'),
            SizedBox(height: 8),
            Text('🕐 Mon–Sat, 9 AM–6 PM IST'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          )
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
            'Are you sure you want to log out from Swasth?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error),
            onPressed: () {
              context.read<AuthProvider>().logout();
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showAddContactSheet(BuildContext context, UserModel user) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXL)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppDimensions.screenPaddingH,
          AppDimensions.spaceLG,
          AppDimensions.screenPaddingH,
          AppDimensions.spaceLG +
              MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Add Emergency Contact',
                style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: AppDimensions.spaceMD),
            TextField(
              controller: nameCtrl,
              decoration:
                  const InputDecoration(hintText: 'Contact name'),
            ),
            const SizedBox(height: AppDimensions.spaceSM),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration:
                  const InputDecoration(hintText: 'Phone number'),
            ),
            const SizedBox(height: AppDimensions.spaceLG),
            AppButton(
              label: 'Add Contact',
              onPressed: () {
                // In production, call auth.addEmergencyContact(...)
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Profile Hero ──────────────────────────────────────────────

class _ProfileHero extends StatelessWidget {
  final UserModel user;

  const _ProfileHero({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
      padding: EdgeInsets.fromLTRB(
        AppDimensions.screenPaddingH,
        MediaQuery.of(context).padding.top + AppDimensions.spaceLG,
        AppDimensions.screenPaddingH,
        AppDimensions.spaceLG,
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.white.withOpacity(0.2),
              border: Border.all(
                  color: AppColors.white.withOpacity(0.5), width: 2),
            ),
            child: Center(
              child: Text(
                user.initials.toUpperCase(),
                style: const TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppDimensions.spaceMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name,
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('+91 ${user.mobile}',
                    style: TextStyle(
                        color: AppColors.white.withOpacity(0.8),
                        fontSize: 13)),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(
                        AppDimensions.radiusFull),
                  ),
                  child: Text(
                    'Blood: ${user.bloodGroup}  •  ${user.locationLabel}',
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_rounded, color: AppColors.white),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

// ── Section Card ──────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 0),
            child: Row(
              children: [
                Icon(icon, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.textPrimary)),
                const Spacer(),
                if (actionLabel != null)
                  TextButton(
                    onPressed: onAction,
                    child: Text(actionLabel!,
                        style: const TextStyle(
                            color: AppColors.primary, fontSize: 13)),
                  ),
              ],
            ),
          ),
          const Divider(height: 12, color: AppColors.border),
          ...children,
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

// ── Tiles ─────────────────────────────────────────────────────

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;

  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textTertiary)),
          const Spacer(),
          Text(value,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: Icon(icon, color: AppColors.primary, size: 20),
      title: Text(label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      trailing: trailing ??
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (value != null)
                Text(value!,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textTertiary)),
              const Icon(Icons.chevron_right_rounded,
                  size: 18, color: AppColors.textTertiary),
            ],
          ),
      onTap: onTap,
    );
  }
}

class _ContactTile extends StatelessWidget {
  final EmergencyContact contact;

  const _ContactTile({required this.contact});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.errorLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person_rounded,
                color: AppColors.error, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(contact.name,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('${contact.relation} • ${contact.mobile}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textTertiary)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.phone_rounded,
                color: AppColors.primary, size: 20),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

class _EmptyTile extends StatelessWidget {
  final String label;

  const _EmptyTile({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(label,
          style: const TextStyle(
              color: AppColors.textTertiary, fontSize: 13)),
    );
  }
}

// ── Stats Card ────────────────────────────────────────────────

class _StatsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final hrp = context.watch<HealthRecordProvider>();

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceMD),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
      ),
      child: Row(
        children: [
          _StatItem(label: 'Records', value: '${hrp.records.length}'),
          _Divider(),
          const _StatItem(label: 'Consults', value: '3'),
          _Divider(),
          const _StatItem(label: 'Reminders', value: '2'),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800)),
          Text(label,
              style: TextStyle(
                  color: AppColors.white.withOpacity(0.8), fontSize: 11)),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 36,
      color: AppColors.white.withOpacity(0.3),
    );
  }
}
