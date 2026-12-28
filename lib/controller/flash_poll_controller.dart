import 'dart:async';
import 'package:get/get.dart';
import 'package:opinion_easy/data/model/flash_poll_model.dart';
import 'package:opinion_easy/data/service/flash_poll_service.dart';
import 'package:opinion_easy/data/service/internet_monitor.dart';
import 'package:opinion_easy/view/home/questions_view.dart';

class FlashPollController extends GetxController {
  final FlashPollService _service = FlashPollService();

  var isLoading = false.obs;
  var flashPolls = <FlashPollModel>[].obs;
  final searchQuery = ''.obs;
  Timer? _ticker;

  @override
  void onInit() {
    super.onInit();
    fetchFlashPolls();
    _startTicker();
  }

  @override
  void onClose() {
    _ticker?.cancel();
    super.onClose();
  }

  void setSearch(String q) {
    searchQuery.value = q;
  }

  List<FlashPollModel> get filteredPolls {
    if (searchQuery.isEmpty) return flashPolls;
    final query = searchQuery.value.toLowerCase();
    return flashPolls.where((p) {
      final qMatch = p.question.toLowerCase().contains(query);
      final catMatch = p.categoryName != null &&
          p.categoryName!.toLowerCase().contains(query);
      final subCatMatch = p.subcategoryName != null &&
          p.subcategoryName!.toLowerCase().contains(query);
      return qMatch || catMatch || subCatMatch;
    }).toList();
  }

  void openPoll(FlashPollModel poll) {
    Get.to(
      () => QuestionView(
        subCategName: poll.subcategoryName ?? "Flash Poll",
        categInt: poll.subcategoryId ?? 0,
        initialQuestionId: poll.id,
      ),
    );
  }

  void _startTicker() {
    _ticker?.cancel();
    // Ticks every second to keep live countdowns animated
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (flashPolls.isNotEmpty) {
        flashPolls.refresh();
      }
    });
  }

  Future<void> fetchFlashPolls() async {
    if (InternetMonitor.isOffline) {
      isLoading.value = false;
      return;
    }
    try {
      isLoading.value = true;
      final results = await _service.fetchFlashPolls();
      flashPolls.assignAll(results.where((p) => !p.isExpired));
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }
}
