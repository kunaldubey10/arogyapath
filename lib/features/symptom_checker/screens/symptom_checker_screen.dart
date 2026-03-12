import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/symptom_model.dart';
import '../../../providers/symptom_provider.dart';
import '../../shared/widgets/app_button.dart';

/// AI Symptom Checker — voice/text/chip selection → rule-based analysis → results
class SymptomCheckerScreen extends StatefulWidget {
  const SymptomCheckerScreen({super.key});

  @override
  State<SymptomCheckerScreen> createState() => _SymptomCheckerScreenState();
}

class _SymptomCheckerScreenState extends State<SymptomCheckerScreen> {
  final _textCtrl = TextEditingController();

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<SymptomProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.symptomTitle),
        actions: [
          if (sp.selectedSymptoms.isNotEmpty)
            TextButton(
              onPressed: sp.clearAll,
              child: const Text('Clear All',
                  style: TextStyle(color: AppColors.white)),
            ),
        ],
      ),
      body: sp.result != null
          // ── Analysis Results ──────────────────────────────
          ? _ResultsView(result: sp.result!)
          // ── Symptom Selection ─────────────────────────────
          : _SymptomSelectionView(
              sp: sp,
              textCtrl: _textCtrl,
            ),
    );
  }
}

// ── Symptom Selection View ────────────────────────────────────

class _SymptomSelectionView extends StatelessWidget {
  final SymptomProvider sp;
  final TextEditingController textCtrl;

  const _SymptomSelectionView({required this.sp, required this.textCtrl});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppDimensions.spaceMD),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AI Health Check',
                  style: TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  'Select your symptoms for a quick analysis.\nWorks offline, no internet needed.',
                  style: TextStyle(
                      color: AppColors.white.withOpacity(0.85),
                      fontSize: 12),
                ),
              ],
            ),
          ).animate().fadeIn().slideY(begin: -0.1, end: 0),

          const SizedBox(height: AppDimensions.spaceLG),

          // ── Text input + voice ───────────────────────────
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: textCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Type a symptom (e.g., headache)...',
                    prefixIcon: Icon(Icons.edit_note_rounded,
                        color: AppColors.textTertiary),
                  ),
                  onSubmitted: (v) {
                    if (v.trim().isNotEmpty) {
                      sp.addFreeTextSymptom(v.trim());
                      textCtrl.clear();
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              // ── Voice button ────────────────────────────
              GestureDetector(
                onTap: () => sp.toggleVoiceListening(),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: sp.isListening ? AppColors.error : AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (sp.isListening
                                ? AppColors.error
                                : AppColors.primary)
                            .withOpacity(0.4),
                        blurRadius: sp.isListening ? 16 : 8,
                        spreadRadius: sp.isListening ? 4 : 0,
                      ),
                    ],
                  ),
                  child: Icon(
                    sp.isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                    color: AppColors.white,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),

          if (sp.isListening)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  const Icon(Icons.graphic_eq_rounded,
                      size: 16, color: AppColors.error),
                  const SizedBox(width: 6),
                  Text(
                    sp.voiceText.isNotEmpty
                        ? '"${sp.voiceText}"'
                        : 'Listening... speak your symptoms',
                    style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 12,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ).animate().fadeIn(),
            ),

          const SizedBox(height: AppDimensions.spaceLG),

          // ── Selected symptom chips ───────────────────────
          if (sp.selectedSymptoms.isNotEmpty) ...[
            const Text(
              'Selected Symptoms',
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  fontSize: 14),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: sp.selectedSymptoms
                  .map(
                    (s) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(
                            AppDimensions.radiusFull),
                        border: Border.all(color: AppColors.primary),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(s,
                              style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13)),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => sp.removeSymptom(s),
                            child: const Icon(Icons.close_rounded,
                                size: 14, color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: AppDimensions.spaceLG),
          ],

          // ── Common symptoms grid ─────────────────────────
          Text(
            'Common Symptoms',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppDimensions.spaceMD),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.2,
            ),
            itemCount: kCommonSymptoms.length,
            itemBuilder: (ctx, i) {
              final symptom = kCommonSymptoms[i];
              final isSelected = sp.selectedSymptoms
                  .contains(symptom.label);
              return GestureDetector(
                onTap: () => sp.toggleSymptom(symptom.label),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryLight
                        : AppColors.white,
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusMD),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.border,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(symptom.emoji,
                          style: const TextStyle(fontSize: 28)),
                      const SizedBox(height: 4),
                      Text(
                        symptom.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                      if (symptom.labelHi.isNotEmpty) ...[
                        Text(
                          symptom.labelHi,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 9,
                              color: AppColors.textTertiary),
                        ),
                      ],
                    ],
                  ),
                ).animate(
                    delay: Duration(milliseconds: 30 * i)),
              );
            },
          ),
          const SizedBox(height: AppDimensions.spaceLG),

          // ── Analyze button ──────────────────────────────
          AppButton(
            label: sp.selectedSymptoms.isEmpty
                ? 'Select at least one symptom'
                : 'Analyse Symptoms (${sp.selectedSymptoms.length})',
            leadingIcon: Icons.biotech_rounded,
            onPressed: sp.selectedSymptoms.isEmpty ? null : sp.analyzeSymptoms,
            isLoading: sp.isAnalyzing,
          ),
          const SizedBox(height: AppDimensions.spaceMD),
          const _DisclaimerText(),
          const SizedBox(height: AppDimensions.spaceLG),
        ],
      ),
    );
  }
}

// ── Results View ─────────────────────────────────────────────

class _ResultsView extends StatelessWidget {
  final SymptomCheckResult result;

  const _ResultsView({required this.result});

  @override
  Widget build(BuildContext context) {
    final sp = context.read<SymptomProvider>();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(AppDimensions.screenPaddingH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Severity Banner ──────────────────────────────
          _SeverityBanner(severity: result.overallSeverity)
              .animate()
              .fadeIn()
              .scale(begin: const Offset(0.95, 0.95)),
          const SizedBox(height: AppDimensions.spaceLG),

          // ── Possible conditions ──────────────────────────
          Text('Possible Conditions',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppDimensions.spaceMD),
          ...result.conditions.asMap().entries.map(
                (e) => _ConditionCard(condition: e.value)
                    .animate(delay: Duration(milliseconds: 100 * e.key))
                    .fadeIn()
                    .slideY(begin: 0.05, end: 0),
              ),
          const SizedBox(height: AppDimensions.spaceLG),

          // ── Home Remedies ────────────────────────────────
          if (result.homeRemedies.isNotEmpty) ...[
            Text('Home Remedies',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ...result.homeRemedies.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('🌿 ',
                        style: TextStyle(fontSize: 14)),
                    Expanded(
                      child: Text(r,
                          style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                              height: 1.4)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceLG),
          ],

          // ── Recommendation ───────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppDimensions.spaceMD),
            decoration: BoxDecoration(
              color: _severityColor(result.overallSeverity).withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
              border: Border.all(
                  color:
                      _severityColor(result.overallSeverity).withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(_severityIcon(result.overallSeverity),
                        color: _severityColor(result.overallSeverity), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Recommendation',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _severityColor(result.overallSeverity),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  result.recommendation,
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.5),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppDimensions.spaceLG),

          // ── Action buttons ───────────────────────────────
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Consult a Doctor',
                  leadingIcon: Icons.videocam_rounded,
                  onPressed: () {},
                ),
              ),
              const SizedBox(width: AppDimensions.spaceMD),
              Expanded(
                child: AppButton(
                  label: 'Check Again',
                  leadingIcon: Icons.refresh_rounded,
                  onPressed: sp.clearAll,
                  isOutlined: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceMD),
          const _DisclaimerText(),
          const SizedBox(height: AppDimensions.spaceLG),
        ],
      ),
    );
  }

  Color _severityColor(SymptomSeverity s) {
    switch (s) {
      case SymptomSeverity.mild:
        return AppColors.success;
      case SymptomSeverity.moderate:
        return AppColors.accent;
      case SymptomSeverity.severe:
        return AppColors.error;
      case SymptomSeverity.emergency:
        return const Color(0xFF9B0000); // Deep red for emergency
    }
  }

  IconData _severityIcon(SymptomSeverity s) {
    switch (s) {
      case SymptomSeverity.mild:
        return Icons.check_circle_rounded;
      case SymptomSeverity.moderate:
        return Icons.warning_rounded;
      case SymptomSeverity.severe:
        return Icons.emergency_rounded;
      case SymptomSeverity.emergency:
        return Icons.local_hospital_rounded;
    }
  }
}

// ── Severity Banner ──────────────────────────────────────────

class _SeverityBanner extends StatelessWidget {
  final SymptomSeverity severity;

  const _SeverityBanner({required this.severity});

  @override
  Widget build(BuildContext context) {
    final color = severity == SymptomSeverity.mild
        ? AppColors.success
        : severity == SymptomSeverity.moderate
            ? AppColors.accent
            : AppColors.error;

    final label = severity == SymptomSeverity.mild
        ? 'Mild Symptoms'
        : severity == SymptomSeverity.moderate
            ? 'Moderate Symptoms — Please Monitor'
            : '⚠️ Severe — Seek Medical Help Now';

    final emoji = severity == SymptomSeverity.mild
        ? '😊'
        : severity == SymptomSeverity.moderate
            ? '😐'
            : '🚨';

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceMD),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Analysis Complete',
                    style: TextStyle(
                        fontSize: 12, color: AppColors.textTertiary)),
                Text(label,
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: color,
                        fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Condition Card ───────────────────────────────────────────

class _ConditionCard extends StatelessWidget {
  final PossibleCondition condition;

  const _ConditionCard({required this.condition});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spaceSM),
      padding: const EdgeInsets.all(AppDimensions.spaceMD),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(condition.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
              ),
              Text(
                '${condition.confidencePercent}% match',
                style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Confidence bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: condition.confidence, // already 0.0–1.0
              minHeight: 6,
              backgroundColor: AppColors.surfaceVariant,
              color: condition.confidence > 0.7
                  ? AppColors.error
                  : condition.confidence > 0.4
                      ? AppColors.accent
                      : AppColors.success,
            ),
          ),
          const SizedBox(height: 6),
          Text(condition.description,
              style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  height: 1.4)),
        ],
      ),
    );
  }
}

// ── Disclaimer ───────────────────────────────────────────────

class _DisclaimerText extends StatelessWidget {
  const _DisclaimerText();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded,
              size: 14, color: AppColors.textTertiary),
          SizedBox(width: 6),
          Expanded(
            child: Text(
              'This analysis is for informational purposes only and '
              'is not a substitute for professional medical advice.',
              style: TextStyle(fontSize: 10, color: AppColors.textTertiary),
            ),
          ),
        ],
      ),
    );
  }
}
