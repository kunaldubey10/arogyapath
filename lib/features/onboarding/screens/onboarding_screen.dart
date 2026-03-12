import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../providers/auth_provider.dart';

/// Onboarding flow — introduced only once on first launch.
/// Premium animated pages + smooth page indicator + skip/continue.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingData> _pages = const [
    _OnboardingData(
      title: 'Consult Doctors\nOnline',
      subtitle:
          'Talk to qualified doctors from the comfort of your home.\nNo travel. No waiting rooms.',
      emoji: '👨‍⚕️',
      gradient: [Color(0xFF0A7EA4), Color(0xFF4AAFC8)],
      accent: AppColors.primarySurface,
    ),
    _OnboardingData(
      title: 'Your Health Records,\nAlways Safe',
      subtitle:
          'All prescriptions, test reports & notes in one place.\nAccessible even without internet.',
      emoji: '📋',
      gradient: [Color(0xFF6C63FF), Color(0xFF9D97FF)],
      accent: Color(0xFFEEEDFF),
    ),
    _OnboardingData(
      title: 'Find Medicines\nNearby',
      subtitle:
          'Check medicine availability, compare prices,\nand get generic alternatives instantly.',
      emoji: '💊',
      gradient: [Color(0xFF2EB872), Color(0xFF5DD19A)],
      accent: Color(0xFFE8F8F1),
    ),
    _OnboardingData(
      title: 'AI Health\nGuidance',
      subtitle:
          'Describe your symptoms and get instant health guidance.\nWorks on low internet too.',
      emoji: '🤖',
      gradient: [Color(0xFFFF8C42), Color(0xFFFFB380)],
      accent: Color(0xFFFFF3EA),
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _finishOnboarding() {
    context.read<AuthProvider>().completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Page View ─────────────────────────────────────────
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (_, i) =>
                _OnboardingPage(data: _pages[i], isActive: i == _currentPage),
          ),

          // ── Bottom Controls ────────────────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BottomControls(
              currentPage: _currentPage,
              totalPages: _pages.length,
              pageController: _pageController,
              onNext: _next,
              onSkip: _finishOnboarding,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Onboarding Page ─────────────────────────────────────────────

class _OnboardingPage extends StatelessWidget {
  final _OnboardingData data;
  final bool isActive;

  const _OnboardingPage({required this.data, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          // ── Hero Section ────────────────────────────────────
          Expanded(
            flex: 5,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: data.gradient,
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Emoji illustration
                    Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          data.emoji,
                          style: const TextStyle(fontSize: 72),
                        ),
                      ),
                    )
                        .animate(target: isActive ? 1 : 0)
                        .scaleXY(begin: 0.7, end: 1.0, duration: 500.ms,
                            curve: Curves.elasticOut)
                        .fade(begin: 0, end: 1, duration: 300.ms),
                  ],
                ),
              ),
            ),
          ),

          // ── Text Content ─────────────────────────────────────
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.screenPaddingH + 4,
                vertical: AppDimensions.spaceXXL,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppDimensions.spaceLG),
                  Text(
                    data.title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.textPrimary,
                      height: 1.2,
                    ),
                  )
                      .animate(target: isActive ? 1 : 0)
                      .slideX(begin: 0.3, end: 0, duration: 500.ms,
                          curve: Curves.easeOutCubic)
                      .fade(begin: 0, end: 1, duration: 400.ms),
                  const SizedBox(height: AppDimensions.spaceLG),
                  Text(
                    data.subtitle,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.6,
                    ),
                  )
                      .animate(target: isActive ? 1 : 0)
                      .slideX(begin: 0.3, end: 0, duration: 600.ms,
                          delay: 100.ms, curve: Curves.easeOutCubic)
                      .fade(begin: 0, end: 1, duration: 400.ms, delay: 100.ms),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bottom Controls ──────────────────────────────────────────────

class _BottomControls extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final PageController pageController;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const _BottomControls({
    required this.currentPage,
    required this.totalPages,
    required this.pageController,
    required this.onNext,
    required this.onSkip,
  });

  bool get _isLast => currentPage == totalPages - 1;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: EdgeInsets.only(
        left: AppDimensions.screenPaddingH,
        right: AppDimensions.screenPaddingH,
        bottom: MediaQuery.of(context).padding.bottom + AppDimensions.spaceLG,
        top: AppDimensions.spaceLG,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // ── Skip ────────────────────────────────────────────
          AnimatedOpacity(
            opacity: _isLast ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 200),
            child: TextButton(
              onPressed: _isLast ? null : onSkip,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textTertiary,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceLG,
                  vertical: AppDimensions.spaceSM,
                ),
              ),
              child: const Text('Skip'),
            ),
          ),

          // ── Page Indicator ───────────────────────────────────
          SmoothPageIndicator(
            controller: pageController,
            count: totalPages,
            effect: WormEffect(
              dotHeight: 8,
              dotWidth: 8,
              activeDotColor: AppColors.primary,
              dotColor: AppColors.border,
              spacing: 6,
            ),
          ),

          // ── Next / Get Started ───────────────────────────────
          GestureDetector(
            onTap: onNext,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 52,
              width: _isLast ? 140 : 52,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRect(
                child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isLast) ...[
                    const Text(
                      'Get Started',
                      style: TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spaceXS),
                  ],
                  const Icon(Icons.arrow_forward_rounded,
                      color: AppColors.white, size: 22),
                ],
              ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Data Model ───────────────────────────────────────────────────

class _OnboardingData {
  final String title;
  final String subtitle;
  final String emoji;
  final List<Color> gradient;
  final Color accent;

  const _OnboardingData({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.gradient,
    required this.accent,
  });
}
