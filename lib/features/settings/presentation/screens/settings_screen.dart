import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Profile & Settings'),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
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
                        color: Theme.of(context).cardTheme.color,
                        border: Border.all(color: AppColors.primary, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Icon(Icons.person, size: 50, color: AppColors.textSecondaryLight),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppColors.neonCyan,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.edit, size: 16, color: Colors.black),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  user?.name ?? 'Student Name',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.titleLarge?.color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? 'student@example.com',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          _buildSectionHeader(context, 'App Settings'),
          _buildSettingsTile(
            context: context,
            title: 'Dark Mode',
            subtitle: 'Toggle app theme',
            icon: isDark ? Icons.dark_mode : Icons.light_mode,
            trailing: Switch(
              value: isDark,
              onChanged: (value) {
                ref.read(themeProvider.notifier).toggleTheme(value);
              },
              activeColor: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          _buildSettingsTile(
            context: context,
            title: 'Notifications',
            subtitle: 'Manage alerts',
            icon: Icons.notifications_none,
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textSecondary),
            onTap: () => context.push('/notifications'),
          ),
          
          const SizedBox(height: 24),
          _buildSectionHeader(context, 'Account'),
          _buildSettingsTile(
            context: context,
            title: 'Edit Profile',
            subtitle: 'Update personal details',
            icon: Icons.person_outline,
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textSecondary),
            onTap: () => context.push('/edit-profile'),
          ),
          const SizedBox(height: 16),
          _buildSettingsTile(
            context: context,
            title: 'Update Interests',
            subtitle: 'Change your career field (${user?.interestField ?? 'Not set'})',
            icon: Icons.star_border,
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textSecondary),
            onTap: () => _showInterestsDialog(context, ref, user?.interestField),
          ),
          const SizedBox(height: 16),
          if (user?.role == 'admin') ...[
            const SizedBox(height: 16),
            _buildSettingsTile(
              context: context,
              title: 'Admin Dashboard',
              subtitle: 'Manage Content',
              icon: Icons.admin_panel_settings,
              iconColor: Colors.purpleAccent,
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textSecondary),
              onTap: () => context.push('/admin'),
            ),
          ],
          const SizedBox(height: 16),
          _buildSettingsTile(
            context: context,
            title: 'Log Out',
            subtitle: 'Sign out of your account',
            icon: Icons.logout,
            iconColor: AppColors.error,
            trailing: const SizedBox.shrink(),
            onTap: () {
              ref.read(authControllerProvider.notifier).signOut();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: AppColors.textSecondaryLight,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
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
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (iconColor ?? AppColors.primary).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor ?? AppColors.primary, size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondaryLight),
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
        title: const Text('Select Interest Field'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return ListTile(
                title: Text(category),
                leading: Radio<String>(
                  value: category,
                  groupValue: currentInterest,
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(authControllerProvider.notifier).updateInterest(value);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Interests updated to $value')),
                      );
                    }
                  },
                ),
                onTap: () {
                  ref.read(authControllerProvider.notifier).updateInterest(category);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Interests updated to $category')),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ],
      ),
    );
  }
}
