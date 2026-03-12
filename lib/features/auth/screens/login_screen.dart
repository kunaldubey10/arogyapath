import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../providers/auth_provider.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/connectivity_banner.dart';

/// Login screen with mobile number input and OTP verification.
/// Production-ready with proper validation, error handling, and animations.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _mobileController = TextEditingController();
  final _mobileFocus = FocusNode();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _mobileController.dispose();
    _mobileFocus.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final success = await context
        .read<AuthProvider>()
        .sendOtp(_mobileController.text.trim());

    if (success && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => OtpScreen(mobile: _mobileController.text.trim()),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Background arc ─────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.38,
              decoration: const BoxDecoration(
                gradient: AppColors.primaryHeroGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(48),
                  bottomRight: Radius.circular(48),
                ),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.screenPaddingH,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppDimensions.space3XL),

                  // ── Logo & Title ───────────────────────────
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text('🏥', style: TextStyle(fontSize: 40)),
                          ),
                        )
                            .animate()
                            .scaleXY(begin: 0, end: 1, duration: 600.ms,
                                curve: Curves.elasticOut),
                        const SizedBox(height: AppDimensions.spaceLG),
                        Text(
                          AppStrings.appName,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.w700,
                              ),
                        ).animate().fadeIn(delay: 200.ms),
                        const SizedBox(height: AppDimensions.spaceXS),
                        Text(
                          AppStrings.appTagline,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: Colors.white.withOpacity(0.85),
                              ),
                        ).animate().fadeIn(delay: 300.ms),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppDimensions.space4XL),

                  // ── Card ──────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(AppDimensions.spaceXXL),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusXXL),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.shadowLight,
                          blurRadius: AppDimensions.shadowBlurLG,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            AppStrings.loginTitle,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: AppDimensions.spaceSM),
                          Text(
                            AppStrings.loginSubtitle,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: AppDimensions.spaceXXL),

                          // ── Mobile Input ─────────────────
                          TextFormField(
                            controller: _mobileController,
                            focusNode: _mobileFocus,
                            keyboardType: TextInputType.phone,
                            maxLength: 10,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: InputDecoration(
                              labelText: AppStrings.enterMobile,
                              hintText: AppStrings.mobileHint,
                              counterText: '',
                              prefixIcon: Padding(
                                padding: const EdgeInsets.only(left: 12, right: 8),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text('🇮🇳',
                                        style: TextStyle(fontSize: 18)),
                                    const SizedBox(width: 8),
                                    Text(
                                      '+91',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                              color: AppColors.textPrimary),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                        width: 1,
                                        height: 20,
                                        color: AppColors.border),
                                  ],
                                ),
                              ),
                              prefixIconConstraints:
                                  const BoxConstraints(minWidth: 0),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'Please enter your mobile number';
                              }
                              if (v.length != 10) {
                                return 'Enter a valid 10-digit number';
                              }
                              return null;
                            },
                            onFieldSubmitted: (_) => _sendOtp(),
                          ),

                          const SizedBox(height: AppDimensions.spaceXXL),

                          // ── Error Message ─────────────────
                          if (auth.error != null) ...[
                            Container(
                              padding: const EdgeInsets.all(
                                  AppDimensions.spaceMD),
                              decoration: BoxDecoration(
                                color: AppColors.errorSurface,
                                borderRadius: BorderRadius.circular(
                                    AppDimensions.radiusSM),
                              ),
                              child: Text(
                                auth.error!,
                                style: const TextStyle(
                                  color: AppColors.error,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppDimensions.spaceLG),
                          ],

                          // ── Send OTP Button ───────────────
                          AppButton(
                            label: AppStrings.sendOtp,
                            isLoading: auth.isLoading,
                            onPressed: _sendOtp,
                          ),

                          const SizedBox(height: AppDimensions.spaceLG),
                          Center(
                            child: Text(
                              'By continuing, you agree to our Terms of Service\nand Privacy Policy',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(height: 1.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate().slideY(begin: 0.2, end: 0, duration: 500.ms,
                      curve: Curves.easeOutCubic).fade(),

                  const SizedBox(height: AppDimensions.spaceXXL),
                  const ConnectivityBanner(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────
// OTP VERIFICATION SCREEN
// ────────────────────────────────────────────────────────────────

/// OTP entry screen — 6-digit PIN input with auto-submit
class OtpScreen extends StatefulWidget {
  final String mobile;

  const OtpScreen({super.key, required this.mobile});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otpController = TextEditingController();

  Future<void> _verify() async {
    if (_otpController.text.length != 6) return;

    final success =
        await context.read<AuthProvider>().verifyOtp(_otpController.text);

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Invalid OTP. Please try again.'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMD)),
        ),
      );
    }
    // On success: AuthProvider notifies listeners → GoRouter redirects to /home
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.screenPaddingH),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppDimensions.spaceXXL),

              // ── Header ──────────────────────────────────────
              const Center(
                child: Text('🔐', style: TextStyle(fontSize: 60)),
              ).animate().scaleXY(begin: 0.5, end: 1.0, duration: 500.ms,
                  curve: Curves.elasticOut),

              const SizedBox(height: AppDimensions.spaceXXL),

              Text(
                AppStrings.enterOtp,
                style: Theme.of(context).textTheme.headlineSmall,
              ).animate().fadeIn().slideY(begin: 0.3, end: 0),

              const SizedBox(height: AppDimensions.spaceSM),
              Text(
                '${AppStrings.otpSentTo}+91 ${widget.mobile}',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.textSecondary),
              ).animate().fadeIn(delay: 100.ms),

              const SizedBox(height: AppDimensions.space4XL),

              // ── OTP Input (6 boxes) ───────────────────────
              _OtpInputRow(
                controller: _otpController,
                onCompleted: _verify,
              ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),

              const SizedBox(height: AppDimensions.spaceXXL),

              // ── Error ────────────────────────────────────
              if (auth.error != null) ...[
                Center(
                  child: Text(
                    auth.error!,
                    style: const TextStyle(color: AppColors.error, fontSize: 13),
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceLG),
              ],

              // ── Verify Button ─────────────────────────────
              AppButton(
                label: AppStrings.verifyOtp,
                isLoading: auth.isLoading,
                onPressed: _verify,
              ),

              const SizedBox(height: AppDimensions.spaceXL),

              // ── Resend OTP ────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Didn't receive OTP? ",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  auth.otpResendSeconds > 0
                      ? Text(
                          '${AppStrings.resendIn}${auth.otpResendSeconds}s',
                          style: const TextStyle(
                            color: AppColors.textTertiary,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        )
                      : TextButton(
                          onPressed: () =>
                              context.read<AuthProvider>().sendOtp(widget.mobile),
                          child: const Text(AppStrings.resendOtp),
                        ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom 6-box OTP input row
class _OtpInputRow extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onCompleted;

  const _OtpInputRow(
      {required this.controller, required this.onCompleted});

  @override
  State<_OtpInputRow> createState() => _OtpInputRowState();
}

class _OtpInputRowState extends State<_OtpInputRow> {
  final List<TextEditingController> _ctrs =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _foci = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    for (final c in _ctrs) c.dispose();
    for (final f in _foci) f.dispose();
    super.dispose();
  }

  void _onChanged(int index, String value) {
    if (value.isNotEmpty && index < 5) {
      _foci[index + 1].requestFocus();
    }
    if (value.isEmpty && index > 0) {
      _foci[index - 1].requestFocus();
    }
    final otp = _ctrs.map((c) => c.text).join();
    widget.controller.text = otp;
    if (otp.length == 6) widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(
        6,
        (i) => SizedBox(
          width: 48,
          height: 56,
          child: TextField(
            controller: _ctrs[i],
            focusNode: _foci[i],
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            maxLength: 1,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: AppColors.primarySurface,
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppDimensions.radiusMD),
                borderSide:
                    const BorderSide(color: AppColors.border, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppDimensions.radiusMD),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppDimensions.radiusMD),
                borderSide:
                    const BorderSide(color: AppColors.border, width: 1),
              ),
            ),
            onChanged: (v) => _onChanged(i, v),
          ),
        ),
      ),
    );
  }
}
