import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class OpinionShareDialog extends StatefulWidget {
  final String question;
  final String userAnswer;
  final int yesPercent;
  final int noPercent;
  final int totalVotes;
  final String referralCode;

  const OpinionShareDialog({
    super.key,
    required this.question,
    required this.userAnswer,
    required this.yesPercent,
    required this.noPercent,
    required this.totalVotes,
    this.referralCode = '',
  });

  static void show(
    BuildContext context, {
    required String question,
    required String userAnswer,
    required int yesPercent,
    required int noPercent,
    required int totalVotes,
    String referralCode = '',
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => OpinionShareDialog(
        question: question,
        userAnswer: userAnswer,
        yesPercent: yesPercent,
        noPercent: noPercent,
        totalVotes: totalVotes,
        referralCode: referralCode,
      ),
    );
  }

  @override
  State<OpinionShareDialog> createState() => _OpinionShareDialogState();
}

class _OpinionShareDialogState extends State<OpinionShareDialog> {
  final GlobalKey _cardKey = GlobalKey();
  bool _isSharing = false;

  bool get _isUserYes => widget.userAnswer.trim().toLowerCase() == 'yes';
  int get _userAgreementPercent => _isUserYes ? widget.yesPercent : widget.noPercent;

  Future<void> _shareImage() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);

    try {
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final Uint8List pngBytes = byteData.buffer.asUint8List();

      final tempDir = await getTemporaryDirectory();
      final file = await File('${tempDir.path}/opinion_take.png').create();
      await file.writeAsBytes(pngBytes);

      final shareText = "Here's my verdict on Daily Opinion:\n"
          "\"${widget.question}\"\n"
          "My Answer: ${widget.userAnswer.toUpperCase()} ($_userAgreementPercent% agreed with me!)\n\n"
          "Vote & Earn points on Daily Opinion: Use code ${widget.referralCode}";

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: shareText,
          subject: "My Verdict on Daily Opinion",
        ),
      );
    } catch (e) {
      debugPrint("Failed to share opinion card: $e");
      Get.snackbar("Share Failed", "Could not generate card image: $e");
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  void _copySummary() {
    final text = "Q: ${widget.question}\n"
        "My Take: ${widget.userAnswer.toUpperCase()} ($_userAgreementPercent% agreed)\n"
        "Join Daily Opinion with code: ${widget.referralCode}";
    Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.lightImpact();
    Get.snackbar("Copied!", "Opinion summary copied to clipboard");
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 20),
      decoration: BoxDecoration(
        color: AppColor.isDark ? const Color(0xFF13131A) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: AppColor.borderLight,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          VS(18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Share Your Opinion",
                style: AppText.h3.copyWith(fontWeight: FontWeight.w800),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close_rounded, color: AppColor.textGrey),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          VS(14),

          // ── The Shareable Opinion Card ────────────────────────
          RepaintBoundary(
            key: _cardKey,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A162B), Color(0xFF12101F)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: const Color(0xFF7C4DFF).withValues(alpha: 0.4),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7C4DFF).withValues(alpha: 0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // App branding header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF7C4DFF), Color(0xFF9D6EFF)],
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.poll_rounded, color: Colors.white, size: 16),
                          ),
                          HS(8),
                          const Text(
                            "DAILY OPINION",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          "${widget.totalVotes} Votes",
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  VS(16),

                  // Question
                  Text(
                    widget.question,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      height: 1.35,
                    ),
                  ),
                  VS(16),

                  // User verdict badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: (_isUserYes ? AppColor.green : AppColor.red).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: (_isUserYes ? AppColor.green : AppColor.red).withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _isUserYes ? Icons.check_circle_rounded : Icons.cancel_rounded,
                          color: _isUserYes ? AppColor.green : AppColor.red,
                          size: 20,
                        ),
                        HS(10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "MY VERDICT: ${widget.userAnswer.toUpperCase()}",
                              style: TextStyle(
                                color: _isUserYes ? AppColor.green : AppColor.red,
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              "$_userAgreementPercent% of voters agreed with me",
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.75),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  VS(14),

                  // Percentage bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      height: 12,
                      child: Row(
                        children: [
                          Flexible(
                            flex: widget.yesPercent > 0 ? widget.yesPercent : 1,
                            child: Container(color: AppColor.green),
                          ),
                          Flexible(
                            flex: widget.noPercent > 0 ? widget.noPercent : 1,
                            child: Container(color: AppColor.red),
                          ),
                        ],
                      ),
                    ),
                  ),
                  VS(6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("YES ${widget.yesPercent}%", style: TextStyle(color: AppColor.green, fontSize: 11, fontWeight: FontWeight.w700)),
                      Text("NO ${widget.noPercent}%", style: TextStyle(color: AppColor.red, fontSize: 11, fontWeight: FontWeight.w700)),
                    ],
                  ),

                  VS(14),
                  Container(height: 1, color: Colors.white.withValues(alpha: 0.1)),
                  VS(12),

                  // Footer Referral
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Think differently?",
                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            "Share your take on Daily Opinion",
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 10),
                          ),
                        ],
                      ),
                      if (widget.referralCode.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF7C4DFF).withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF7C4DFF).withValues(alpha: 0.5)),
                          ),
                          child: Text(
                            "Code: ${widget.referralCode}",
                            style: const TextStyle(
                              color: Color(0xFFD1C4E9),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          VS(20),

          // ── Action Buttons ────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _copySummary,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: AppColor.borderLight),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text("Copy Text"),
                ),
              ),
              HS(12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: _isSharing ? null : _shareImage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C4DFF),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: _isSharing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.ios_share_rounded, size: 18),
                  label: Text(
                    _isSharing ? "Generating..." : "Share Card",
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
