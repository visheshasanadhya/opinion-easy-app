import 'dart:convert';
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:opinion_easy/data/model/sub_categ_model.dart';
import 'api_client.dart';

class SubCategService {
  Future<List<SubCategModel>> fetchSubCateg(int categId,
      [String? searchQuery]) async {
    final baseUrl = "${ApiEndpoints.subCategory}/$categId";
    final urlString = searchQuery != null && searchQuery.trim().isNotEmpty
        ? '$baseUrl?search=${Uri.encodeComponent(searchQuery.trim())}'
        : baseUrl;
    final url = Uri.parse(urlString);
    var response = await ApiClient.getPublic(url);
    if (response.statusCode == 200) {
      final dynamic decoded = jsonDecode(response.body);
      final List<dynamic> jsonList = decoded['data'] ?? decoded;
      return jsonList.map((json) => SubCategModel.fromJson(json)).toList();
    } else {
      throw Exception("Failed to fetch sub categories ${response.statusCode}");
    }
  }
}
