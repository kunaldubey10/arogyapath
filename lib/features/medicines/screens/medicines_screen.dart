import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/medicine_model.dart';
import '../../../providers/medicine_provider.dart';
import '../../shared/widgets/app_button.dart';
import '../widgets/medicine_card.dart';

/// Medicine availability checker — search + categories + pharmacies + reminders
class MedicinesScreen extends StatefulWidget {
  const MedicinesScreen({super.key});

  @override
  State<MedicinesScreen> createState() => _MedicinesScreenState();
}

class _MedicinesScreenState extends State<MedicinesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _searchCtrl = TextEditingController();

  static const _categories = [
    'All', 'Antibiotics', 'Pain Relief', 'Diabetes', 'BP & Heart',
    'Vitamins', 'Children', 'Generic',
  ];
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MedicineProvider>().initialize();
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.medicineTitle),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Search'),
            Tab(text: 'Pharmacies'),
            Tab(text: 'Reminders'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _SearchTab(
            searchCtrl: _searchCtrl,
            categories: _categories,
            selectedCategory: _selectedCategory,
            onCategoryChanged: (c) => setState(() => _selectedCategory = c),
          ),
          const _PharmaciesTab(),
          const _RemindersTab(),
        ],
      ),
    );
  }
}

// ── Search Tab ────────────────────────────────────────────────

class _SearchTab extends StatelessWidget {
  final TextEditingController searchCtrl;
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onCategoryChanged;

  const _SearchTab({
    required this.searchCtrl,
    required this.categories,
    required this.selectedCategory,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<MedicineProvider>(
      builder: (ctx, mp, _) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppDimensions.screenPaddingH,
                AppDimensions.spaceMD,
                AppDimensions.screenPaddingH,
                0),
            child: Column(
              children: [
                // ── Search bar ────────────────────────────────
                TextField(
                  controller: searchCtrl,
                  onChanged: mp.searchMedicines,
                  decoration: InputDecoration(
                    hintText: AppStrings.medicineSearch,
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: AppColors.textTertiary),
                    suffixIcon: searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              searchCtrl.clear();
                              mp.searchMedicines('');
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceMD),

                // ── Category chips ────────────────────────────
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppDimensions.spaceSM),
                    itemBuilder: (_, i) {
                      final cat = categories[i];
                      final isActive = cat == selectedCategory;
                      return GestureDetector(
                        onTap: () {
                          onCategoryChanged(cat);
                          mp.filterByCategory(cat == 'All' ? '' : cat);
                        },
                        child: AnimatedContainer(
                          duration: 200.ms,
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
                            cat,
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
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${mp.medicines.length} medicines found',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textTertiary),
                  ),
                ),
              ],
            ),
          ),

          // ── Medicine list ─────────────────────────────────
          Expanded(
            child: mp.isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.primary))
                : mp.medicines.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('💊',
                                style: TextStyle(fontSize: 48)),
                            SizedBox(height: 16),
                            Text('No medicines found',
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 16)),
                            SizedBox(height: 8),
                            Text(
                              'Try searching by name or generic compound',
                              style: TextStyle(
                                  color: AppColors.textTertiary,
                                  fontSize: 12),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(
                            AppDimensions.screenPaddingH),
                        physics: const BouncingScrollPhysics(),
                        itemCount: mp.medicines.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppDimensions.spaceMD),
                        itemBuilder: (ctx, i) {
                          final med = mp.medicines[i];
                          return MedicineCard(
                            medicine: med,
                            onAddReminder: () =>
                                _showReminderDialog(ctx, med),
                          ).animate(
                              delay: Duration(
                                  milliseconds: 40 * i))
                              .fadeIn()
                              .slideY(begin: 0.05, end: 0);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  void _showReminderDialog(
      BuildContext context, MedicineModel medicine) {
    final mp = context.read<MedicineProvider>();
    TimeOfDay selectedTime = const TimeOfDay(hour: 8, minute: 0);
    final freqNotifier = ValueNotifier<String>('Once Daily');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXL)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setLocal) => Padding(
          padding: EdgeInsets.fromLTRB(
            AppDimensions.screenPaddingH,
            AppDimensions.spaceLG,
            AppDimensions.screenPaddingH,
            AppDimensions.spaceLG +
                MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Reminder for ${medicine.name}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: AppDimensions.spaceLG),
              const Text('Frequency',
                  style: TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ValueListenableBuilder<String>(
                valueListenable: freqNotifier,
                builder: (_, freq, __) => Wrap(
                  spacing: 8,
                  children: ['Once Daily', 'Twice Daily', 'Thrice Daily']
                      .map((f) => GestureDetector(
                            onTap: () => freqNotifier.value = f,
                            child: AppChip(
                                label: f, isSelected: freq == f),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: AppDimensions.spaceLG),
              AppButton(
                label: 'Set Reminder',
                onPressed: () {
                  mp.addReminder(
                    MedicineReminder(
                      id: const Uuid().v4(),
                      medicineId: medicine.id,
                      medicineName: medicine.name,
                      times: ['08:00'],
                      days: ['daily'],
                      dosage: '1 tablet',
                      isActive: true,
                      startDate: DateTime.now(),
                    ),
                  );
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text('Reminder set for ${medicine.name}'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Pharmacies Tab ────────────────────────────────────────────

class _PharmaciesTab extends StatelessWidget {
  const _PharmaciesTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<MedicineProvider>(
      builder: (_, mp, __) {
        final pharmacies = mp.pharmacies;
        if (pharmacies.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('🏪', style: TextStyle(fontSize: 48)),
                SizedBox(height: 16),
                Text('No pharmacies nearby',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 16)),
              ],
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
          physics: const BouncingScrollPhysics(),
          itemCount: pharmacies.length,
          separatorBuilder: (_, __) =>
              const SizedBox(height: AppDimensions.spaceMD),
          itemBuilder: (_, i) {
            final p = pharmacies[i];
            return Container(
              padding: const EdgeInsets.all(AppDimensions.spaceMD),
              decoration: BoxDecoration(
                color: AppColors.white,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.accentLight,
                          borderRadius:
                              BorderRadius.circular(AppDimensions.radiusMD),
                        ),
                        child: const Icon(Icons.local_pharmacy_rounded,
                            color: AppColors.accent, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15)),
                            Text(p.address,
                                style: const TextStyle(
                                    color: AppColors.textTertiary,
                                    fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: p.isOpen
                              ? AppColors.successLight
                              : AppColors.errorLight,
                          borderRadius: BorderRadius.circular(
                              AppDimensions.radiusFull),
                        ),
                        child: Text(
                          p.isOpen ? '🟢 Open' : '🔴 Closed',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                            color:
                                p.isOpen ? AppColors.success : AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          size: 14, color: AppColors.textTertiary),
                      const SizedBox(width: 4),
                      Text(p.displayDistance,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textTertiary)),
                      const SizedBox(width: 12),
                      const Icon(Icons.schedule_rounded,
                          size: 14, color: AppColors.textTertiary),
                      const SizedBox(width: 4),
                      Text(p.openHours,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textTertiary)),
                      const Spacer(),
                      if (p.homeDelivery)
                        const Row(
                          children: [
                            Icon(Icons.delivery_dining_rounded,
                                size: 14, color: AppColors.primary),
                            SizedBox(width: 3),
                            Text('Delivery',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ).animate(delay: Duration(milliseconds: 50 * i)).fadeIn();
          },
        );
      },
    );
  }
}

// ── Reminders Tab ─────────────────────────────────────────────

class _RemindersTab extends StatelessWidget {
  const _RemindersTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<MedicineProvider>(
      builder: (_, mp, __) {
        if (mp.reminders.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('⏰', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 16),
                const Text('No reminders set',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 18)),
                const SizedBox(height: 8),
                const Text(
                  'Search for a medicine and tap "Set Reminder"',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textTertiary),
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: 'Search Medicines',
                  leadingIcon: Icons.search_rounded,
                  onPressed: () {},
                  isOutlined: true,
                ),
              ],
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
          physics: const BouncingScrollPhysics(),
          itemCount: mp.reminders.length,
          separatorBuilder: (_, __) =>
              const SizedBox(height: AppDimensions.spaceSM),
          itemBuilder: (ctx, i) {
            final r = mp.reminders[i];
            return Container(
              padding: const EdgeInsets.all(AppDimensions.spaceMD),
              decoration: BoxDecoration(
                color: AppColors.white,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: r.isActive
                          ? AppColors.primaryLight
                          : AppColors.surfaceVariant,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.medication_rounded,
                        color: r.isActive
                            ? AppColors.primary
                            : AppColors.textTertiary,
                        size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.medicineName,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700)),
                        Text(r.times.isEmpty ? 'Daily' : r.times.join(', '),
                            style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textTertiary)),
                      ],
                    ),
                  ),
                  Switch(
                    value: r.isActive,
                    onChanged: (_) => mp.toggleReminder(r.id),
                  ),
                ],
              ),
            ).animate(delay: Duration(milliseconds: 40 * i)).fadeIn();
          },
        );
      },
    );
  }
}
