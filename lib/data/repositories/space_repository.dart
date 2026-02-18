import '../datasources/api_client.dart';
import '../models/space_model.dart';

class SpaceRepository {
  final ApiClient _apiClient;

  SpaceRepository(this._apiClient);

  Future<List<SpaceModel>> getAll() async {
    final response = await _apiClient.get('/spaces');
    return (response['data'] as List).map((e) => SpaceModel.fromJson(e)).toList();
  }

  Future<SpaceModel> getById(String id) async {
    final response = await _apiClient.get('/spaces/$id');
    return SpaceModel.fromJson(response['data']);
  }

  Future<SpaceModel> create({
    required String name,
    required String type,
    required String currency,
    String? displayName,
  }) async {
    final response = await _apiClient.post('/spaces', body: {
      'name': name,
      'type': type,
      'currency': currency,
      if (displayName != null) 'displayName': displayName,
    });
    return SpaceModel.fromJson(response['data']);
  }

  Future<SpaceModel> update(String id, {String? name, String? currency}) async {
    final response = await _apiClient.put('/spaces/$id', body: {
      if (name != null) 'name': name,
      if (currency != null) 'currency': currency,
    });
    return SpaceModel.fromJson(response['data']);
  }

  Future<void> delete(String id) async {
    await _apiClient.delete('/spaces/$id');
  }

  Future<List<SpaceMemberModel>> getMembers(String spaceId) async {
    final response = await _apiClient.get('/spaces/$spaceId/members');
    return (response['data'] as List).map((e) => SpaceMemberModel.fromJson(e)).toList();
  }

  Future<List<SpaceMemberModel>> addMember(String spaceId, {
    required String userId,
    required String displayName,
    String role = 'editor',
  }) async {
    final response = await _apiClient.post('/spaces/$spaceId/members', body: {
      'userId': userId,
      'displayName': displayName,
      'role': role,
    });
    return (response['data'] as List).map((e) => SpaceMemberModel.fromJson(e)).toList();
  }

  Future<List<SpaceMemberModel>> updateMember(String spaceId, String memberId, {String? role}) async {
    final response = await _apiClient.put('/spaces/$spaceId/members/$memberId', body: {
      if (role != null) 'role': role,
    });
    return (response['data'] as List).map((e) => SpaceMemberModel.fromJson(e)).toList();
  }

  Future<List<SpaceMemberModel>> removeMember(String spaceId, String memberId) async {
    final response = await _apiClient.delete('/spaces/$spaceId/members/$memberId');
    return (response['data'] as List).map((e) => SpaceMemberModel.fromJson(e)).toList();
  }
}
