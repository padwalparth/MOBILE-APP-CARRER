import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ai_career_guide/core/theme/colors.dart';
import 'package:ai_career_guide/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

class PrivacyControlsScreen extends ConsumerWidget {
  const PrivacyControlsScreen({super.key});

  Future<void> _deleteAIData(BuildContext context, String uid) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete AI Data?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'This will permanently erase your chat history and interests. Your recommendation engine will reset. This cannot be undone.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete Everything'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await FirebaseFirestore.instance.collection('memory').doc(uid).delete();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('AI memory cleared successfully.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateChangesProvider).value;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('PRIVACY & SAFETY', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 2, color: Colors.white)),
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('YOUR DATA'),
            const SizedBox(height: 16),
            _buildPrivacyTile(
              icon: Icons.auto_awesome_rounded,
              title: 'AI Personalization',
              subtitle: 'Manage what we know about your goals and interests.',
              trailing: Switch(
                value: true,
                onChanged: (v) {},
                activeColor: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            _buildPrivacyTile(
              icon: Icons.history_rounded,
              title: 'Clear Chat Memory',
              subtitle: 'Wipe all conversation history with PathwayIQ.',
              onTap: () => user != null ? _deleteAIData(context, user.id) : null,
            ),
            const SizedBox(height: 40),
            _buildSectionHeader('SAFETY'),
            const SizedBox(height: 16),
            _buildPrivacyTile(
              icon: Icons.family_restroom_rounded,
              title: 'Parental Controls',
              subtitle: 'Enable oversight for users under 18.',
              onTap: () {},
            ),
            const SizedBox(height: 12),
            _buildPrivacyTile(
              icon: Icons.verified_user_rounded,
              title: 'Data Sharing',
              subtitle: 'We never sell your data to third parties.',
              onTap: () {},
            ),
            const SizedBox(height: 48),
            Center(
              child: Text(
                'YOUR DATA IS ENCRYPTED AND SECURE',
                style: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2),
    );
  }

  Widget _buildPrivacyTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
          child: Icon(icon, color: AppColors.primary, size: 22),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
        subtitle: Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        trailing: trailing,
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}
