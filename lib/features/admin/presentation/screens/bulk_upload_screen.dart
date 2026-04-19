import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/services/supabase_service.dart';

class BulkUploadScreen extends ConsumerStatefulWidget {
  const BulkUploadScreen({super.key});

  @override
  ConsumerState<BulkUploadScreen> createState() => _BulkUploadScreenState();
}

class _BulkUploadScreenState extends ConsumerState<BulkUploadScreen> {
  final _controller = TextEditingController();
  bool _isProcessing = false;
  String? _results;

  Future<void> _processCsv() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _isProcessing = true;
      _results = null;
    });

    try {
      final lines = text.split('\n');
      final List<Map<String, dynamic>> batch = [];

      // Skip header line if it contains 'name'
      int startIndex = lines[0].toLowerCase().contains('name') ? 1 : 0;

      for (var i = startIndex; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty) continue;

        final parts = line.split(',');
        if (parts.length < 5) continue;

        batch.add({
          'name': parts[0].trim(),
          'location': parts[1].trim(),
          'affiliation': parts[2].trim(),
          'rating': double.tryParse(parts[3].trim()) ?? 4.0,
          'website': parts[4].trim(),
          'is_government': parts.length > 5 ? parts[5].trim().toLowerCase() == 'true' : false,
          'category': parts.length > 6 ? parts[6].trim().split('|').first : 'Engineering',
        });
      }

      if (batch.isNotEmpty) {
        await SupabaseService.client.from('colleges').upsert(batch, onConflict: 'name');
        setState(() {
          _results = 'Successfully imported ${batch.length} colleges to Supabase.';
          _controller.clear();
        });
      }
    } catch (e) {
      setState(() {
        _results = 'Error: ${e.toString()}';
      });
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('BULK CSV UPLOAD', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 2, color: Colors.white)),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'PASTE CSV DATA',
              style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const Text(
                     'Format: name, location, affiliation, rating, website, isGovernment (T/F), category',
                     style: TextStyle(color: Colors.white24, fontSize: 9, fontStyle: FontStyle.italic),
                   ),
                   const SizedBox(height: 16),
                   TextField(
                     controller: _controller,
                     maxLines: 10,
                     style: const TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'monospace', fontWeight: FontWeight.w500),
                     cursorColor: AppColors.primary,
                     decoration: const InputDecoration(
                       hintText: 'IIT Bombay, Powai (Mumbai), IIT Council, 5.0, https://iitb.ac.in, true, Engineering',
                       hintStyle: TextStyle(color: Colors.white10, fontSize: 13),
                       border: InputBorder.none,
                     ),
                   ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (_results != null)
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: _results!.startsWith('Error') ? AppColors.error.withOpacity(0.1) : AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _results!.startsWith('Error') ? AppColors.error.withOpacity(0.3) : AppColors.success.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(
                      _results!.startsWith('Error') ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
                      color: _results!.startsWith('Error') ? AppColors.error : AppColors.success,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _results!, 
                        style: TextStyle(
                          color: _results!.startsWith('Error') ? AppColors.error : AppColors.success, 
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        )
                      ),
                    ),
                  ],
                ),
              ),
            ElevatedButton(
              onPressed: _isProcessing ? null : _processCsv,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 0,
              ),
              child: _isProcessing 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.black))
                : const Text('START SUPABASE IMPORT', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1, fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }
}
