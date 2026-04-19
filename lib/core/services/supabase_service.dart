import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static const String url = 'https://bpxdulfznbxlbxugzimz.supabase.co';
  static const String anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJweGR1bGZ6bmJ4bGJ4dWd6aW16Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzY1MTU4MDgsImV4cCI6MjA5MjA5MTgwOH0.AyS2m72l0mQc2bKtu6o6a8frvqLHvcstRlDju8xbu2s';

  static Future<void> initialize() async {
    await Supabase.initialize(url: url, anonKey: anonKey);
  }

  static SupabaseClient get client => Supabase.instance.client;
}
