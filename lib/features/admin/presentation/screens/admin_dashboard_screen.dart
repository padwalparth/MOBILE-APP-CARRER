import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/utils/data_seeder.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.apps),
            tooltip: 'Browse App',
            onPressed: () => context.go('/main'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authControllerProvider.notifier).signOut();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildAdminActionCard(
            context,
            'Manage Exams',
            'View Entrance Exams List',
            Icons.event_note,
            AppColors.neonCyan,
            '/exams', 
          ),
          const SizedBox(height: 16),
          _buildAdminActionCard(
            context,
            'Manage Colleges',
            'View College Directory',
            Icons.school,
            AppColors.neonPurple,
            '/main/directory',
          ),
          const SizedBox(height: 16),
          _buildAdminActionCard(
            context,
            'Manage Courses',
            'View Course Catalog',
            Icons.book,
            Colors.orangeAccent,
            '/main/directory',
          ),
          const SizedBox(height: 16),
          _buildAdminActionCard(
            context,
            'Seed Initial Data',
            'Populate 50 Colleges & Exams',
            Icons.data_thresholding,
            Colors.green,
            '', // No route, will handle with custom logic
            isSeedAction: true,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
            // Quick Add Action
            _showAddOptions(context);
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('Add New'),
      ),
    );
  }

  void _showAddOptions(BuildContext context) {
      showModalBottomSheet(
          context: context,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                  ListTile(
                      leading: const Icon(Icons.event_note, color: AppColors.primary),
                      title: Text('Add Exam', style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color)),
                      onTap: () {
                          context.pop();
                          context.push('/admin/add-exam');
                      },
                  ),
                  ListTile(
                      leading: const Icon(Icons.school, color: AppColors.secondary),
                      title: Text('Add College', style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color)),
                      onTap: () {
                          context.pop();
                          context.push('/admin/add-college');
                      },
                  ),
                  ListTile(
                      leading: const Icon(Icons.book, color: Colors.orangeAccent),
                      title: Text('Add Course', style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color)),
                      onTap: () {
                          Navigator.pop(context);
                          context.push('/admin/add-course');
                      },
                  ),
              ],
          ),
      );
  }

  Widget _buildAdminActionCard(BuildContext context, String title, String subtitle, IconData icon, Color color, String route, {bool isSeedAction = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(title, style: TextStyle(color: Theme.of(context).textTheme.titleLarge?.color, fontWeight: FontWeight.bold, fontSize: 18)),
        subtitle: Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(subtitle, style: const TextStyle(color: AppColors.textSecondaryLight)),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, color: AppColors.textSecondaryLight, size: 16),
        onTap: () async {
            if (isSeedAction) {
              try {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Seeding data...')),
                );
                await DataSeeder.seedData();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Data seeded successfully!')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error seeding data: $e')),
                );
              }
            } else {
              context.push(route);
            }
        },
      ),
    );
  }
}
