import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/colors.dart';
import '../providers/theme_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/domain/entities/user_entity.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final authState = ref.watch(authStateChangesProvider);
    final user = authState.value;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'PROFILE & SETTINGS',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Colors.white, letterSpacing: 2),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        physics: const BouncingScrollPhysics(),
        children: [
          // Profile Header
          Center(
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.surface,
                        border: Border.all(color: AppColors.primary.withOpacity(0.5), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.2),
                            blurRadius: 30,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Icon(Icons.person_rounded, size: 50, color: Colors.white.withOpacity(0.2)),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white24),
                      ),
                      child: const Icon(Icons.edit_rounded, size: 16, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  user?.name?.toUpperCase() ?? 'STUDENT NAME',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  user?.email?.toLowerCase() ?? 'student@example.com',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.4),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.9, 0.9)),
          ),
          const SizedBox(height: 48),

          _buildSectionHeader('APP SETTINGS'),
          _buildSettingsTile(
            context: context,
            title: 'Dark Mode',
            subtitle: 'Toggle premium dark theme',
            icon: Icons.dark_mode_rounded,
            trailing: Switch(
              value: isDark,
              onChanged: (value) {
                ref.read(themeProvider.notifier).toggleTheme(value);
              },
              activeColor: AppColors.primary,
              activeTrackColor: AppColors.primary.withOpacity(0.3),
            ),
          ).animate().fadeIn(delay: 100.ms).slideX(begin: 0.1),
          
          _buildSettingsTile(
            context: context,
            title: 'Notifications',
            subtitle: 'Manage your career alerts',
            icon: Icons.notifications_rounded,
            trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white.withOpacity(0.2)),
            onTap: () => context.push('/notifications'),
          ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.1),
          
          const SizedBox(height: 32),
          _buildSectionHeader('ACCOUNT'),
          _buildSettingsTile(
            context: context,
            title: 'Edit Profile',
            subtitle: 'Update your personal details',
            icon: Icons.person_outline_rounded,
            trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white.withOpacity(0.2)),
            onTap: () => context.push('/edit-profile'),
          ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.1),
          
          _buildSettingsTile(
            context: context,
            title: 'Privacy & Safety',
            subtitle: 'Manage your AI data & parental consent',
            icon: Icons.security_rounded,
            trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white.withOpacity(0.2)),
            onTap: () => context.push('/privacy'),
          ).animate().fadeIn(delay: 350.ms).slideX(begin: 0.1),
          
          _buildSettingsTile(
            context: context,
            title: 'Update Interests',
            subtitle: 'Career field: ${user?.interestField ?? 'Not set'}',
            icon: Icons.auto_awesome_rounded,
            trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white.withOpacity(0.2)),
            onTap: () => _showInterestsDialog(context, ref, user?.interestField),
          ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.1),
          
          if (user?.role == 'admin') ...[
            _buildSettingsTile(
              context: context,
              title: 'Admin Dashboard',
              subtitle: 'Manage Application Content',
              icon: Icons.admin_panel_settings_rounded,
              iconColor: Colors.purpleAccent,
              trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white.withOpacity(0.2)),
              onTap: () => context.push('/admin'),
            ).animate().fadeIn(delay: 500.ms).slideX(begin: 0.1),
          ],
          
          _buildSettingsTile(
            context: context,
            title: 'Log Out',
            subtitle: 'Sign out of your session',
            icon: Icons.logout_rounded,
            iconColor: AppColors.error,
            trailing: const SizedBox.shrink(),
            onTap: () {
              ref.read(authControllerProvider.notifier).signOut();
            },
          ).animate().fadeIn(delay: 600.ms).slideX(begin: 0.1),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 4),
      child: Text(
        title,
        style: TextStyle(
          color: AppColors.primary.withOpacity(0.8),
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    Widget? trailing,
    Color? iconColor,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: (iconColor ?? AppColors.primary).withOpacity(0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: iconColor ?? AppColors.primary, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: Colors.white,
            letterSpacing: -0.3,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.3), fontWeight: FontWeight.w500),
        ),
        trailing: trailing,
      ),
    );
  }

  void _showInterestsDialog(BuildContext context, WidgetRef ref, String? currentInterest) {
    final List<String> categories = ['Engineering', 'Medical', 'Management', 'Commerce', 'Arts', 'Science', 'Law', 'Technical'];
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: AppColors.glassBorder)),
        title: const Text('SELECT INTEREST FIELD', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: categories.length,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final category = categories[index];
              final isSelected = category == currentInterest;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary.withOpacity(0.1) : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isSelected ? AppColors.primary : AppColors.glassBorder),
                ),
                child: ListTile(
                  title: Text(category, style: TextStyle(color: isSelected ? Colors.white : Colors.white70, fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500)),
                  trailing: isSelected ? const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 20) : null,
                  onTap: () {
                    ref.read(authControllerProvider.notifier).updateInterest(category);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppColors.primary,
                        content: Text('Interests updated to $category', style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('CANCEL', style: TextStyle(color: Colors.white.withOpacity(0.3), fontWeight: FontWeight.w800, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
