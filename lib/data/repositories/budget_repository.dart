import '../datasources/api_client.dart';
import '../models/budget_model.dart';

class BudgetRepository {
  final ApiClient _apiClient;

  BudgetRepository(this._apiClient);

  Future<List<BudgetModel>> getAll(String spaceId) async {
    final response = await _apiClient.get('/budgets/space/$spaceId');
    return (response['data'] as List).map((e) => BudgetModel.fromJson(e)).toList();
  }

  Future<BudgetModel> getById(String id) async {
    final response = await _apiClient.get('/budgets/$id');
    return BudgetModel.fromJson(response['data']);
  }

  Future<BudgetModel> create({
    required String spaceId,
    required String period,
    required double totalAmount,
    required DateTime startDate,
    required DateTime endDate,
    Map<String, CategoryBudgetModel>? categoryBudgets,
    Map<String, MemberBudgetModel>? memberBudgets,
    List<int>? alertThresholds,
  }) async {
    final response = await _apiClient.post('/budgets/space/$spaceId', body: {
      'period': period,
      'totalAmount': totalAmount,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      if (categoryBudgets != null) 'categoryBudgets': categoryBudgets.map((k, v) => MapEntry(k, v.toJson())),
      if (memberBudgets != null) 'memberBudgets': memberBudgets.map((k, v) => MapEntry(k, v.toJson())),
      if (alertThresholds != null) 'alertThresholds': alertThresholds,
    });
    return BudgetModel.fromJson(response['data']);
  }

  Future<BudgetModel> update(String id, Map<String, dynamic> data) async {
    final response = await _apiClient.put('/budgets/$id', body: data);
    return BudgetModel.fromJson(response['data']);
  }

  Future<void> delete(String id) async {
    await _apiClient.delete('/budgets/$id');
  }

  Future<List<Map<String, dynamic>>> checkAlerts(String spaceId) async {
    final response = await _apiClient.get('/budgets/space/$spaceId/alerts');
    return (response['data'] as List).cast<Map<String, dynamic>>();
  }
}
