import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseService {
  static SupabaseClient? _client;
  
  static SupabaseClient get client {
    if (_client == null) {
      throw Exception('Supabase not configured. Using static data mode.');
    }
    return _client!;
  }

  static Future<void> initialize() async {
    try {
      await dotenv.load();
      
      final supabaseUrl = dotenv.env['SUPABASE_URL'];
      final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'];
      
      // Check if credentials are provided and not placeholder values
      if (supabaseUrl == null || supabaseAnonKey == null ||
          supabaseUrl.contains('your_supabase_project_url_here') ||
          supabaseAnonKey.contains('your_supabase_anon_key_here')) {
        print(' Supabase credentials not configured. Using static data mode.');
        print('   Add your credentials to .env file for database features.');
        _client = null;
        return;
      }

      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
      );
      
      _client = Supabase.instance.client;
      print('Supabase initialized successfully!');
    } catch (e) {
      print('⚠️  Supabase initialization failed: $e');
      print('   Using static data mode. Check your .env file.');
      _client = null;
    }
  }

  static User? getCurrentUser() {
    return client.auth.currentUser;
  }

  static String? getCurrentUserId() {
    return client.auth.currentUser?.id;
  }

  static bool get isAuthenticated {
    return client.auth.currentUser != null;
  }
}
