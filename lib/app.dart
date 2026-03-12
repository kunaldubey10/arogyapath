import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'core/constants/app_colors.dart';
import 'providers/auth_provider.dart';
import 'providers/consultation_provider.dart';
import 'providers/medicine_provider.dart';
import 'providers/health_record_provider.dart';
import 'providers/symptom_provider.dart';
import 'features/onboarding/screens/onboarding_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/navigation/main_navigation.dart';

/// Root application widget — sets up MultiProvider, theme, and routing
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ConsultationProvider()),
        ChangeNotifierProvider(create: (_) => MedicineProvider()),
        ChangeNotifierProvider(create: (_) => HealthRecordProvider()),
        ChangeNotifierProvider(create: (_) => SymptomProvider()),
      ],
      child: MaterialApp(
        title: 'Swasth — Rural Health',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _AppEntry(),
      ),
    );
  }
}

/// Selects the first screen based on session/onboarding state
class _AppEntry extends StatelessWidget {
  const _AppEntry();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // Show loading until preferences are loaded
    if (!auth.isInitialized) {
      return const Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.local_hospital_rounded,
                  color: AppColors.white, size: 56),
              SizedBox(height: 16),
              Text(
                'Swasth',
                style: TextStyle(
                    color: AppColors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 8),
              Text(
                'Rural Health Platform',
                style: TextStyle(
                    color: AppColors.white, fontSize: 14),
              ),
              SizedBox(height: 40),
              CircularProgressIndicator(
                  color: AppColors.white, strokeWidth: 2),
            ],
          ),
        ),
      );
    }

    // Route based on state
    if (!auth.isOnboarded) return const OnboardingScreen();
    if (!auth.isLoggedIn) return const LoginScreen();
    return const MainNavigation();
  }
}


