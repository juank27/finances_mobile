import '../datasources/api_client.dart';
import '../models/expense_model.dart';

class ExpenseRepository {
  final ApiClient _apiClient;

  ExpenseRepository(this._apiClient);

  Future<List<ExpenseModel>> getAll(String spaceId, {
    String? startDate,
    String? endDate,
    String? categoryId,
    String? paymentMethod,
  }) async {
    final queryParams = <String, String>{
      'spaceId': spaceId,
      if (startDate != null) 'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
      if (categoryId != null) 'categoryId': categoryId,
      if (paymentMethod != null) 'paymentMethod': paymentMethod,
    };
    
    final queryString = queryParams.entries.map((e) => '${e.key}=${e.value}').join('&');
    final response = await _apiClient.get('/expenses?$queryString');
    return (response['data'] as List).map((e) => ExpenseModel.fromJson(e)).toList();
  }

  Future<ExpenseModel> getById(String id) async {
    final response = await _apiClient.get('/expenses/$id');
    return ExpenseModel.fromJson(response['data']);
  }

  Future<ExpenseModel> create({
    required String spaceId,
    required double amount,
    required String currency,
    required String description,
    required String categoryId,
    String? subcategoryId,
    required DateTime date,
    required String paymentMethod,
    required String type,
    required String paidBy,
    String? splitMethod,
    Map<String, SplitModel>? splits,
    String? receiptURL,
    List<String>? tags,
    bool isRecurring = false,
    String? recurrenceRule,
  }) async {
    final response = await _apiClient.post('/expenses', body: {
      'spaceId': spaceId,
      'amount': amount,
      'currency': currency,
      'description': description,
      'categoryId': categoryId,
      if (subcategoryId != null) 'subcategoryId': subcategoryId,
      'date': date.toIso8601String(),
      'paymentMethod': paymentMethod,
      'type': type,
      'paidBy': paidBy,
      if (splitMethod != null) 'splitMethod': splitMethod,
      if (splits != null) 'splits': splits.map((k, v) => MapEntry(k, v.toJson())),
      if (receiptURL != null) 'receiptURL': receiptURL,
      if (tags != null) 'tags': tags,
      'isRecurring': isRecurring,
      if (recurrenceRule != null) 'recurrenceRule': recurrenceRule,
    });
    return ExpenseModel.fromJson(response['data']);
  }

  Future<ExpenseModel> update(String id, Map<String, dynamic> data) async {
    final response = await _apiClient.put('/expenses/$id', body: data);
    return ExpenseModel.fromJson(response['data']);
  }

  Future<void> delete(String id) async {
    await _apiClient.delete('/expenses/$id');
  }

  Future<Map<String, dynamic>> getSummary(String spaceId, {String? startDate, String? endDate}) async {
    final queryParams = <String, String>{
      if (startDate != null) 'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
    };
    final queryString = queryParams.isNotEmpty ? '?${queryParams.entries.map((e) => '${e.key}=${e.value}').join('&')} : '';
    final response = await _apiClient.get('/expenses/summary/$spaceId$queryString');
    return response['data'];
  }
}
