import 'dart:convert';
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:opinion_easy/data/model/categories_model.dart';
import 'api_client.dart';

class CategoriesService {
  Future<CategoryModel> fetchCategories([String? searchQuery]) async {
    final urlString = searchQuery != null && searchQuery.trim().isNotEmpty
        ? '${ApiEndpoints.categories}?search=${Uri.encodeComponent(searchQuery.trim())}'
        : ApiEndpoints.categories;
    final url = Uri.parse(urlString);
    var response = await ApiClient.getPublic(url);
    final responseData = jsonDecode(response.body);
    return CategoryModel.fromJson(responseData);
  }
}
