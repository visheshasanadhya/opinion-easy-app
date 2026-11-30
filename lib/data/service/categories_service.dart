import 'dart:convert';
import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:opinion_easy/data/model/categories_model.dart';
import 'api_client.dart';

class CategoriesService {
  Future<CategoryModel> fetchCategories() async {
    final url = Uri.parse(ApiEndpoints.categories);
    debugPrint("🌐 [CategoriesService] GET: $url");
    var response = await ApiClient.get(url);

    debugPrint("📥 [CategoriesService] StatusCode: ${response.statusCode}");
    dev.log(response.body, name: 'CategoriesService.response');
    debugPrint("📥 [CategoriesService] Response: ${response.body}");

    final responseData = jsonDecode(response.body);
    return CategoryModel.fromJson(responseData);
  }
}
