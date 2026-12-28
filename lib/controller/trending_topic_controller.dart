import 'package:get/get.dart';
import 'package:opinion_easy/data/model/trending_topic_model.dart';
import 'package:opinion_easy/data/service/trending_topic_service.dart';
import 'package:opinion_easy/view/home/questions_view.dart';

class TrendingTopicController extends GetxController {
  final TrendingTopicService _service = TrendingTopicService();

  final isLoading = false.obs;
  final topics = <TrendingTopicModel>[].obs;
  final selectedCategoryId = RxnInt();
  final searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchTopics();
  }

  Future<void> fetchTopics({int? categoryId, String? search}) async {
    try {
      isLoading.value = true;
      final list = await _service.fetchTrendingTopics(
        categoryId: categoryId ?? selectedCategoryId.value,
        search: search ?? searchQuery.value,
      );
      topics.assignAll(list);
    } finally {
      isLoading.value = false;
    }
  }

  void filterByCategory(int? categoryId) {
    selectedCategoryId.value = categoryId;
    fetchTopics(categoryId: categoryId);
  }

  void setSearch(String q) {
    searchQuery.value = q;
    fetchTopics(search: q);
  }

  void openTopic(TrendingTopicModel topic) {
    if (topic.subcategoryId == null) return;
    Get.to(() => QuestionView(
          subCategName: topic.subcategoryName ?? topic.categoryName ?? 'Trending',
          categInt: topic.subcategoryId!,
          initialQuestionId: topic.id,
        ));
  }
}
