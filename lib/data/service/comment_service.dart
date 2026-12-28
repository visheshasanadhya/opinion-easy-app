import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:opinion_easy/data/service/api_client.dart';

class CommentService {
  Future<int?> incrementView(int questionId) async {
    final url = Uri.parse('${ApiEndpoints.questions}/$questionId/view');
    final res = await ApiClient.post(url, apiName: 'Increment Question View API');
    final decoded = jsonDecode(res.body);
    if (decoded is Map && decoded['status'] == true) {
      final v = decoded['views_count'];
      return v is num ? v.toInt() : int.tryParse(v?.toString() ?? '');
    }
    return null;
  }

  Future<Map<String, dynamic>> fetchComments(
    int questionId, {
    String sort = 'top',
  }) async {
    final url =
        Uri.parse('${ApiEndpoints.questions}/$questionId/comments?sort=$sort');
    final res = await ApiClient.get(url, apiName: 'Fetch Comments API');
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> postComment({
    required int questionId,
    required String body,
    int? parentId,
    File? imageFile,
  }) async {
    final url = Uri.parse('${ApiEndpoints.questions}/$questionId/comments');

    if (imageFile != null) {
      final req = http.MultipartRequest('POST', url);
      final token = await ApiClient.getToken();
      req.headers['Accept'] = 'application/json';
      if (token != null && token.isNotEmpty) {
        req.headers['Authorization'] = 'Bearer $token';
      }
      req.fields['body'] = body;
      if (parentId != null) req.fields['parent_id'] = parentId.toString();
      req.files.add(await http.MultipartFile.fromPath('image', imageFile.path));

      final res = await ApiClient.sendMultipart(
        req,
        apiName: 'Post Comment API',
      );
      return jsonDecode(res.body) as Map<String, dynamic>;
    }

    final payload = {
      'body': body,
      if (parentId != null) 'parent_id': parentId,
    };
    final res = await ApiClient.post(
      url,
      apiName: 'Post Comment API',
      body: jsonEncode(payload),
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> editComment(int commentId, String body) async {
    final url = Uri.parse('${ApiEndpoints.comments}/$commentId');
    final res = await ApiClient.put(
      url,
      apiName: 'Edit Comment API',
      body: jsonEncode({'body': body}),
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> deleteComment(int commentId) async {
    final url = Uri.parse('${ApiEndpoints.comments}/$commentId');
    final res = await ApiClient.delete(url, apiName: 'Delete Comment API');
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> voteComment(int commentId, int vote) async {
    final url = Uri.parse('${ApiEndpoints.comments}/$commentId/vote');
    final res = await ApiClient.post(
      url,
      apiName: 'Vote Comment API',
      body: jsonEncode({'vote': vote}),
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> reportComment(
    int commentId, {
    String reason = 'Inappropriate content',
  }) async {
    final url = Uri.parse('${ApiEndpoints.comments}/$commentId/report');
    final res = await ApiClient.post(
      url,
      apiName: 'Report Comment API',
      body: jsonEncode({'reason': reason}),
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }
}
