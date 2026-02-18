import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/datasources/api_client.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/models/user_model.dart';

final apiClientProvider = Provider<ApiClient>((ref) => apiClient);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(apiClientProvider));
});

final currentUserProvider = StateNotifierProvider<CurrentUserNotifier, AsyncValue<UserModel?>>((ref) {
  return CurrentUserNotifier(ref.watch(authRepositoryProvider), ref.watch(apiClientProvider));
});

class CurrentUserNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final AuthRepository _authRepository;
  final ApiClient _apiClient;

  CurrentUserNotifier(this._authRepository, this._apiClient) : super(const AsyncValue.loading()) {
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token != null) {
        _apiClient.setToken(token);
        final user = await _authRepository.verifyToken();
        state = AsyncValue.data(user);
      } else {
        state = const AsyncValue.data(null);
      }
    } catch (e) {
      state = const AsyncValue.data(null);
    }
  }

  Future<void> signInWithGoogle(String idToken, String token) async {
    state = const AsyncValue.loading();
    try {
      _apiClient.setToken(token);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      final user = await _authRepository.verifyToken();
      state = AsyncValue.data(user);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updateProfile({
    String? displayName,
    String? preferredCurrency,
    String? language,
    bool? biometricEnabled,
  }) async {
    final currentUser = state.valueOrNull;
    if (currentUser == null) return;

    try {
      final updatedUser = await _authRepository.updateProfile(
        displayName: displayName,
        preferredCurrency: preferredCurrency,
        language: language,
        biometricEnabled: biometricEnabled,
      );
      state = AsyncValue.data(updatedUser);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> logout() async {
    _authRepository.logout();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    state = const AsyncValue.data(null);
  }
}

final authStateProvider = Provider<AsyncValue<UserModel?>>((ref) {
  return ref.watch(currentUserProvider);
});
