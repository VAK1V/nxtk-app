import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String supabaseUrl = 'https://gwqtajwdellwxavfkfqn.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imd3cXRhandkZWxsd3hhdmZrZnFuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzIxODk1MTMsImV4cCI6MjA4Nzc2NTUxM30.TbfGu-jA1GDuxq4shEJ8gFxxTJKuBmksh3-bq3bWsC0'; 
  
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }
  
  static SupabaseClient get client => Supabase.instance.client;
}