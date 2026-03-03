import 'package:finance_tracker_app/core/dio_client.dart';
import 'package:finance_tracker_app/models/category.dart';

class CategoryRepository {
  final DioClient _dioClient;

  CategoryRepository(this._dioClient);

  Future<List<Category>> getCategories() async {
    final response = await _dioClient.dio.get('/categories');
    return (response.data as List).map((e) => Category.fromJson(e)).toList();
  }

  Future<Category> createCategory({
    required String name,
    required String type,
    String? color,
    String? icon,
  }) async {
    final body = {
      'name': name,
      'type': type,
      if (color != null && color.isNotEmpty) 'color': color,
      if (icon != null && icon.isNotEmpty) 'icon': icon,
    };

    final response = await _dioClient.dio.post('/categories', data: body);
    return Category.fromJson(response.data);
  }

  Future<void> deleteCategory(String id) async {
    await _dioClient.dio.delete('/categories/$id');
  }

  Future<Category> updateCategory(
    String id, {
    required String name,
    String? color,
    String? icon,
  }) async {
    final response = await _dioClient.dio.patch('/categories/$id', data: {
      'name': name,
      if (color != null && color.isNotEmpty) 'color': color,
      if (icon != null && icon.isNotEmpty) 'icon': icon,
    });
    return Category.fromJson(response.data);
  }
}
