import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/health_record_model.dart';
import '../../../providers/health_record_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../shared/widgets/app_button.dart';
import '../widgets/record_timeline_tile.dart';

/// Digital health records screen — offline-first timeline with QR code sharing
class HealthRecordsScreen extends StatefulWidget {
  const HealthRecordsScreen({super.key});

  @override
  State<HealthRecordsScreen> createState() => _HealthRecordsScreenState();
}

class _HealthRecordsScreenState extends State<HealthRecordsScreen> {
  HealthRecordType? _filterType;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().currentUser;
      if (user != null) {
        context.read<HealthRecordProvider>().loadRecords(user.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final hrp = context.watch<HealthRecordProvider>();
    final records = _filterType == null
        ? hrp.records
        : hrp.records
            .where((r) => r.type == _filterType)
            .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.recordsTitle),
        actions: [
          // ── QR Code share button ──────────────────────────────
          IconButton(
            icon: const Icon(Icons.qr_code_rounded),
            tooltip: 'Share Health ID',
            onPressed: () => _showQrCodeSheet(context),
          ),
          // ── Sync button ───────────────────────────────────────
          Stack(
            children: [
              IconButton(
                icon: hrp.isSyncing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ))
                    : const Icon(Icons.sync_rounded),
                tooltip: 'Sync Records',
                onPressed: hrp.isSyncing ? null : hrp.syncToCloud,
              ),
              if (hrp.pendingSyncCount > 0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${hrp.pendingSyncCount}',
                        style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Pending sync banner ─────────────────────────────
          if (hrp.pendingSyncCount > 0)
            Container(
              width: double.infinity,
              color: AppColors.accentLight,
              padding: const EdgeInsets.symmetric(
                  vertical: 8, horizontal: AppDimensions.screenPaddingH),
              child: Row(
                children: [
                  const Icon(Icons.cloud_upload_rounded,
                      size: 16, color: AppColors.accent),
                  const SizedBox(width: 8),
                  Text(
                    '${hrp.pendingSyncCount} record(s) pending sync',
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.accent,
                        fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: hrp.syncToCloud,
                    child: const Text(
                      'Sync Now',
                      style: TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                          fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

          // ── Filter chips ────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.screenPaddingH,
                vertical: AppDimensions.spaceSM),
            child: SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _FilterChip(
                    label: 'All',
                    isSelected: _filterType == null,
                    color: AppColors.primary,
                    onTap: () => setState(() => _filterType = null),
                  ),
                  const SizedBox(width: 8),
                  ...HealthRecordType.values.map(
                    (t) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _FilterChip(
                        label: _typeLabel(t),
                        isSelected: _filterType == t,
                        color: _typeColor(t),
                        onTap: () => setState(() =>
                            _filterType = _filterType == t ? null : t),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Record count ────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.screenPaddingH),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${records.length} records',
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textTertiary),
              ),
            ),
          ),

          // ── Timeline list ────────────────────────────────────
          Expanded(
            child: hrp.isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.primary))
                : records.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('📋', style: TextStyle(fontSize: 48)),
                            SizedBox(height: 16),
                            Text('No records found',
                                style: TextStyle(
                                    fontSize: 18,
                                    color: AppColors.textPrimary)),
                            SizedBox(height: 8),
                            Text(
                              'Add your health documents to keep\nthem offline and synced',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.screenPaddingH,
                          vertical: AppDimensions.spaceSM,
                        ),
                        physics: const BouncingScrollPhysics(),
                        itemCount: records.length,
                        itemBuilder: (ctx, i) => RecordTimelineTile(
                          record: records[i],
                          isFirst: i == 0,
                          isLast: i == records.length - 1,
                        )
                            .animate(
                                delay: Duration(milliseconds: 50 * i))
                            .fadeIn()
                            .slideX(begin: -0.05, end: 0),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddRecordSheet(context),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  // ── QR Code bottom sheet ──────────────────────────────────────

  void _showQrCodeSheet(BuildContext context) {
    final hrp = context.read<HealthRecordProvider>();
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    final qrData = hrp.getPatientQrData(user.id, user.name);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXL)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceLG),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Your Health ID',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'Show this QR code to your doctor for instant access to your health records.',
              textAlign: TextAlign.center,
              style:
                  TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: AppDimensions.spaceLG),
            // ── QR Widget ──────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
              ),
              child: QrImageView(
                data: qrData,
                version: QrVersions.auto,
                size: 200,
                backgroundColor: AppColors.white,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: AppColors.primary,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              user.name,
              style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 16),
            ),
            Text(
              'ID: ${user.id.substring(0, 12).toUpperCase()}',
              style: const TextStyle(
                  color: AppColors.textTertiary, fontSize: 12),
            ),
            const SizedBox(height: AppDimensions.spaceLG),
            AppButton(label: 'Close', onPressed: () => Navigator.pop(context)),
          ],
        ),
      ),
    );
  }

  // ── Add record sheet ──────────────────────────────────────────

  void _showAddRecordSheet(BuildContext context) {
    final hrp = context.read<HealthRecordProvider>();
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final titleCtrl = TextEditingController();
    final typeNotifier = ValueNotifier<HealthRecordType>(
        HealthRecordType.prescription);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXL)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppDimensions.screenPaddingH,
          AppDimensions.spaceLG,
          AppDimensions.screenPaddingH,
          AppDimensions.spaceLG + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add New Record',
                style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: AppDimensions.spaceMD),
            TextField(
              controller: titleCtrl,
              decoration:
                  const InputDecoration(hintText: 'Record title'),
            ),
            const SizedBox(height: AppDimensions.spaceMD),
            const Text('Record Type',
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            ValueListenableBuilder<HealthRecordType>(
              valueListenable: typeNotifier,
              builder: (_, type, __) => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: HealthRecordType.values.map((t) {
                  return GestureDetector(
                    onTap: () => typeNotifier.value = t,
                    child: AppChip(
                      label: _typeLabel(t),
                      isSelected: type == t,
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceLG),
            AppButton(
              label: 'Add Record',
              onPressed: () {
                if (titleCtrl.text.isEmpty) return;
                hrp.addRecord(
                  HealthRecord(
                    id: const Uuid().v4(),
                    patientId: user.id,
                    type: typeNotifier.value,
                    title: titleCtrl.text,
                    recordDate: DateTime.now(),
                    createdAt: DateTime.now(),
                  ),
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Record added successfully'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _typeLabel(HealthRecordType t) {
    switch (t) {
      case HealthRecordType.prescription:
        return 'Prescription';
      case HealthRecordType.labReport:
        return 'Lab Report';
      case HealthRecordType.vaccination:
        return 'Vaccination';
      case HealthRecordType.doctorNote:
        return 'Doctor Note';
      case HealthRecordType.medicalHistory:
        return 'Medical History';
      case HealthRecordType.xRay:
        return 'X-Ray';
      case HealthRecordType.scan:
        return 'Scan';
      case HealthRecordType.other:
        return 'Other';
    }
  }

  Color _typeColor(HealthRecordType t) {
    switch (t) {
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

// ── Filter chip ───────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 200.ms,
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          border: Border.all(
              color: isSelected ? color : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? AppColors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
