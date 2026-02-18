import '../datasources/api_client.dart';
import '../models/user_model.dart';

class AuthRepository {
  final ApiClient _apiClient;

  AuthRepository(this._apiClient);

  Future<UserModel> googleSignIn(String idToken) async {
    final response = await _apiClient.post('/auth/google', body: {'idToken': idToken});
    _apiClient.setToken(response['data']['token']);
    return UserModel.fromJson(response['data']['user']);
  }

  Future<UserModel> verifyToken() async {
    final response = await _apiClient.post('/auth/verify');
    return UserModel.fromJson(response['data']['user']);
  }

  Future<UserModel> updateProfile({
    String? displayName,
    String? preferredCurrency,
    String? language,
    bool? biometricEnabled,
  }) async {
    final response = await _apiClient.put('/auth/profile', body: {
      if (displayName != null) 'displayName': displayName,
      if (preferredCurrency != null) 'preferredCurrency': preferredCurrency,
      if (language != null) 'language': language,
      if (biometricEnabled != null) 'biometricEnabled': biometricEnabled,
    });
    return UserModel.fromJson(response['data']);
  }

  void logout() {
    _apiClient.setToken(null);
  }

  void setToken(String token) {
    _apiClient.setToken(token);
  }
}
