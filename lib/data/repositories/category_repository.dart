import '../datasources/api_client.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final ApiClient _apiClient;

  CategoryRepository(this._apiClient);

  Future<List<CategoryModel>> getAll({String? spaceId}) async {
    final queryString = spaceId != null ? '?spaceId=$spaceId' : '';
    final response = await _apiClient.get('/categories$queryString');
    return (response['data'] as List).map((e) => CategoryModel.fromJson(e)).toList();
  }

  Future<CategoryModel> create({
    required String name,
    required String icon,
    required String color,
    String? spaceId,
    List<SubcategoryModel>? subcategories,
  }) async {
    final response = await _apiClient.post('/categories', body: {
      'name': name,
      'icon': icon,
      'color': color,
      if (spaceId != null) 'spaceId': spaceId,
      if (subcategories != null) 'subcategories': subcategories.map((e) => e.toJson()).toList(),
    });
    return CategoryModel.fromJson(response['data']);
  }
}
