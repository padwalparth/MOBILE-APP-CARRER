import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/theme/colors.dart';
import 'package:ai_career_guide/features/auth/presentation/providers/auth_provider.dart';
import 'package:ai_career_guide/core/services/supabase_service.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateChangesProvider);
    final firebaseUser = FirebaseAuth.instance.currentUser;
    final supabaseUser = SupabaseService.client.auth.currentUser;
    
    // FAST PATH: If both are synchronously null, we are definitely NOT logged in.
    // Show the button immediately.
    final isProbablyNotLoggedIn = firebaseUser == null && supabaseUser == null;
    
    // We only show the loader if we are in a loading state AND we aren't obviously logged out.
    final isAuthenticating = authState.isLoading && !isProbablyNotLoggedIn;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          color: AppColors.background,
        ),
        child: Stack(
          children: [
            // Subtle Background Gradient Blobs
            Positioned(
              top: -100,
              right: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withOpacity(0.1),
                ),
              ),
            ),
            Positioned(
              bottom: -50,
              left: -50,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent.withOpacity(0.1),
                ),
              ),
            ),
            
            // Main Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Modern Logo
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 70,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 40),
                  
                  // App Name with modern typography
                  const Text(
                    'PathwayIQ',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Sophisticated Tagline
                  const Text(
                    'YOUR AI-POWERED CAREER GUIDE',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2.0,
                      color: Colors.white38,
                    ),
                  ),
                  const SizedBox(height: 80),
                  
                  // Loader while authenticating
                  if (isAuthenticating)
                    const CircularProgressIndicator(color: AppColors.primary),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
