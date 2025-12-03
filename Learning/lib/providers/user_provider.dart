// lib/providers/user_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:onfinty_store/models/user.dart';

// User state provider
final userProvider = StateNotifierProvider<UserNotifier, User?>((ref) {
  return UserNotifier();
});

class UserNotifier extends StateNotifier<User?> {
  UserNotifier() : super(mockUser); // Start with mock user

  // Update user info
  void updateUser(User user) {
    state = user;
  }

  // Update avatar
  void updateAvatar(String avatarUrl) {
    if (state != null) {
      state = state!.copyWith(avatarUrl: avatarUrl);
    }
  }

  // Update profile
  void updateProfile({String? name, String? email, String? phone}) {
    if (state != null) {
      state = state!.copyWith(
        name: name ?? state!.name,
        email: email ?? state!.email,
        phone: phone ?? state!.phone,
      );
    }
  }

  // Logout
  void logout() {
    state = null;
  }
}

// Authentication state provider
final isAuthenticatedProvider = Provider<bool>((ref) {
  final user = ref.watch(userProvider);
  return user != null;
});