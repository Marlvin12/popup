import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:popup_app/app/services/supabase_service.dart';
import 'package:popup_app/data/user_model.dart';

class AuthService {
  static const String _usersTableName = 'users';

  // Sign up with email and password
  static Future<UserModel?> signUp({
    required String email,
    required String password,
    String? firstName,
    String? lastName,
    String? universityName,
    String? major,
    YearInSchool? yearInSchool,
  }) async {
    try {
      final response = await SupabaseService.client.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user != null) {
        // Extract university domain from email
        final universityDomain = email.split('@').last;
        
        // Create user profile in the users table
        final userProfile = {
          'id': response.user!.id,
          'email': email,
          'first_name': firstName,
          'last_name': lastName,
          'university_domain': universityDomain,
          'university_name': universityName,
          'major': major,
          'year_in_school': yearInSchool?.name,
          'display_name': firstName != null && lastName != null ? '$firstName $lastName' : null,
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        };

        final profileResponse = await SupabaseService.client
            .from(_usersTableName)
            .insert(userProfile)
            .select()
            .single();

        return UserModel.fromJson(profileResponse);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to sign up: $e');
    }
  }

  // Sign in with email and password
  static Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await SupabaseService.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        return await getCurrentUserProfile();
      }
      return null;
    } catch (e) {
      throw Exception('Failed to sign in: $e');
    }
  }

  // Sign out
  static Future<void> signOut() async {
    try {
      await SupabaseService.client.auth.signOut();
    } catch (e) {
      throw Exception('Failed to sign out: $e');
    }
  }

  // Get current user profile
  static Future<UserModel?> getCurrentUserProfile() async {
    try {
      final user = SupabaseService.getCurrentUser();
      if (user == null) return null;

      final response = await SupabaseService.client
          .from(_usersTableName)
          .select()
          .eq('id', user.id)
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to get user profile: $e');
    }
  }

  // Update user profile
  static Future<UserModel> updateUserProfile(UserModel userModel) async {
    try {
      final userdata = userModel.toJson();
      userdata['updated_at'] = DateTime.now().toIso8601String();
      
      final response = await SupabaseService.client
          .from(_usersTableName)
          .update(userdata)
          .eq('id', userModel.id)
          .select()
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update user profile: $e');
    }
  }

  // Check if user is authenticated
  static bool get isAuthenticated => SupabaseService.isAuthenticated;

  // Get current user ID
  static String? get currentUserId => SupabaseService.getCurrentUserId();

  // Reset password
  static Future<void> resetPassword(String email) async {
    try {
      await SupabaseService.client.auth.resetPasswordForEmail(email);
    } catch (e) {
      throw Exception('Failed to reset password: $e');
    }
  }

  // Update password
  static Future<void> updatePassword(String newPassword) async {
    try {
      await SupabaseService.client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } catch (e) {
      throw Exception('Failed to update password: $e');
    }
  }

  // Update email
  static Future<void> updateEmail(String newEmail) async {
    try {
      await SupabaseService.client.auth.updateUser(
        UserAttributes(email: newEmail),
      );
      
      // Update email in the users table as well
      final userId = currentUserId;
      if (userId != null) {
        await SupabaseService.client
            .from(_usersTableName)
            .update({
              'email': newEmail,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', userId);
      }
    } catch (e) {
      throw Exception('Failed to update email: $e');
    }
  }

  // Listen to auth state changes
  static Stream<AuthState> get authStateChanges {
    return SupabaseService.client.auth.onAuthStateChange;
  }

  // Delete user account
  static Future<void> deleteAccount() async {
    try {
      final userId = currentUserId;
      if (userId == null) {
        throw Exception('No authenticated user found');
      }

      // Soft delete - mark account as inactive instead of hard delete
      await SupabaseService.client
          .from(_usersTableName)
          .update({
            'account_status': 'inactive',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', userId);

      await signOut();
    } catch (e) {
      throw Exception('Failed to delete account: $e');
    }
  }
}
