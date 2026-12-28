import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/comment_controller.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:opinion_easy/data/model/comment_model.dart';
import 'package:opinion_easy/view/home/reply_composer_view.dart';
import 'package:share_plus/share_plus.dart';

class QuestionCommentsSection extends StatefulWidget {
  final int questionId;
  final String questionText;

  const QuestionCommentsSection({
    super.key,
    required this.questionId,
    required this.questionText,
  });

  @override
  State<QuestionCommentsSection> createState() =>
      _QuestionCommentsSectionState();
}

class _QuestionCommentsSectionState extends State<QuestionCommentsSection> {
  final CommentController controller = Get.isRegistered<CommentController>()
      ? Get.find<CommentController>()
      : Get.put(CommentController());
  final TextEditingController _commentCtrl = TextEditingController();

  static const List<String> _quickEmojis = [
    '❤️',
    '🙌',
    '🔥',
    '👏',
    '😢',
    '😍',
    '😮',
    '😂',
  ];

  void _appendEmoji(String emoji) {
    final next = '${_commentCtrl.text}$emoji';
    _commentCtrl.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
  }

  @override
  void initState() {
    super.initState();
    controller.loadComments(widget.questionId);
  }

  @override
  void didUpdateWidget(covariant QuestionCommentsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.questionId != widget.questionId) {
      controller.loadComments(widget.questionId);
    }
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendComment() async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    final ok = await controller.postComment(
      questionId: widget.questionId,
      body: text,
    );
    if (ok) _commentCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final profileAvatar = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>().profile.value?.profilePic
        : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: AppDeco.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header + Count ──
          Obx(() => Row(
                children: [
                  const Icon(Icons.forum_rounded,
                      size: 18, color: AppColor.primary),
                  HS(8),
                  Text(
                    'Comments (${controller.totalComments.value})',
                    style: AppText.body.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              )),
          VS(12),

          // ── Sort Chips: Top | Newest | Oldest | Most Liked ──
          Obx(() {
            final current = controller.sortBy.value;
            final sorts = [
              ('top', 'Top'),
              ('newest', 'Newest'),
              ('oldest', 'Oldest'),
              ('most_liked', 'Most Liked'),
            ];
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: sorts.map((s) {
                  final active = current == s.$1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        s.$2,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: active ? Colors.white : AppColor.textGrey,
                        ),
                      ),
                      selected: active,
                      selectedColor: AppColor.primary,
                      backgroundColor: AppColor.cardAlt,
                      showCheckmark: false,
                      side: BorderSide(
                        color: active ? AppColor.primary : AppColor.borderFaint,
                      ),
                      onSelected: (_) => controller.changeSort(s.$1),
                    ),
                  );
                }).toList(),
              ),
            );
          }),
          VS(12),

          // ── Quick Emoji Bar ──
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _quickEmojis.map((emoji) {
                return InkWell(
                  onTap: () => _appendEmoji(emoji),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: Text(
                      emoji,
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          VS(8),

          // ── Add Comment Input ──
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColor.primary.withValues(alpha: 0.16),
                child: ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: profileAvatar ?? '',
                    width: 36,
                    height: 36,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => const Icon(
                      Icons.person_rounded,
                      size: 18,
                      color: AppColor.primary,
                    ),
                  ),
                ),
              ),
              HS(10),
              Expanded(
                child: TextField(
                  controller: _commentCtrl,
                  style: AppText.bodySm,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendComment(),
                  decoration: InputDecoration(
                    hintText: 'Add a comment...',
                    hintStyle: AppText.captionSm,
                    filled: true,
                    fillColor: AppColor.cardAlt,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: AppColor.borderFaint),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: AppColor.borderFaint),
                    ),
                  ),
                ),
              ),
              HS(8),
              Obx(() => InkWell(
                    onTap: controller.isPosting.value ? null : _sendComment,
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColor.primary,
                        shape: BoxShape.circle,
                      ),
                      child: controller.isPosting.value
                          ? const Padding(
                              padding: EdgeInsets.all(10),
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.send_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                    ),
                  )),
            ],
          ),
          VS(14),

          // ── Comments List ──
          Obx(() {
            if (controller.isLoading.value && controller.comments.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            }
            if (controller.comments.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 36),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'No comments yet',
                        style: AppText.h3.copyWith(fontWeight: FontWeight.w700),
                      ),
                      VS(6),
                      Text(
                        'Start the conversation.',
                        style: AppText.captionSm,
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              children: controller.comments
                  .map((c) => _commentTile(context, c, depth: 0))
                  .toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _commentTile(BuildContext context, QuestionComment c,
      {required int depth}) {
    final isExpanded = controller.expandedCommentIds.contains(c.id);
    final hasReplies = c.replies.isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(
        left: depth > 0 ? 18 : 0,
        top: 10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: depth > 0
                  ? AppColor.cardAlt.withValues(alpha: 0.7)
                  : AppColor.cardAlt,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColor.borderFaint),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Avatar | Name | Time | Edited | Menu
                Row(
                  children: [
                    CircleAvatar(
                      radius: 15,
                      backgroundColor:
                          AppColor.primary.withValues(alpha: 0.16),
                      child: ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: c.userAvatar ?? '',
                          width: 30,
                          height: 30,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => Text(
                            c.userName.isNotEmpty
                                ? c.userName[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColor.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    HS(8),
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              c.userName,
                              style: AppText.bodySm
                                  .copyWith(fontWeight: FontWeight.w700),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          HS(6),
                          Text(
                            '· ${c.timeAgo}${c.isEdited ? " · Edited" : ""}',
                            style: AppText.captionSm.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    if (c.isOwner)
                      PopupMenuButton<String>(
                        icon: Icon(Icons.more_vert_rounded,
                            size: 16, color: AppColor.textGrey),
                        padding: EdgeInsets.zero,
                        onSelected: (val) {
                          if (val == 'edit') _showEditDialog(c);
                          if (val == 'delete') _showDeleteDialog(c);
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined, size: 16),
                                SizedBox(width: 8),
                                Text('Edit'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline_rounded,
                                    size: 16, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Delete',
                                    style: TextStyle(color: Colors.red)),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                VS(6),

                // Comment body
                Text(c.body, style: AppText.bodySm),

                // Optional attached image
                if (c.image != null && c.image!.isNotEmpty) ...[
                  VS(8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: CachedNetworkImage(
                      imageUrl: c.image!,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
                VS(8),

                // Actions: Upvote | Score | Downvote | Reply | Share | Report
                Row(
                  children: [
                    _iconBtn(
                      icon: Icons.arrow_upward_rounded,
                      color: c.userVote == 1
                          ? AppColor.green
                          : AppColor.textGrey,
                      onTap: () => controller.voteComment(c.id, 1),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        '${c.score}',
                        style: AppText.captionSm.copyWith(
                          fontWeight: FontWeight.w700,
                          color: c.userVote == 1
                              ? AppColor.green
                              : (c.userVote == -1
                                  ? AppColor.red
                                  : AppColor.textWhite),
                        ),
                      ),
                    ),
                    _iconBtn(
                      icon: Icons.arrow_downward_rounded,
                      color:
                          c.userVote == -1 ? AppColor.red : AppColor.textGrey,
                      onTap: () => controller.voteComment(c.id, -1),
                    ),
                    HS(12),
                    _textAction(
                      icon: Icons.chat_bubble_outline_rounded,
                      label: 'Reply',
                      onTap: () =>
                          Get.to(() => ReplyComposerView(parentComment: c)),
                    ),
                    HS(12),
                    _textAction(
                      icon: Icons.share_outlined,
                      label: 'Share',
                      onTap: () => SharePlus.instance.share(
                        ShareParams(
                          text:
                              '"${c.body}" — ${c.userName} on "${widget.questionText}" (Opinion Easy)',
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (!c.isOwner)
                      _textAction(
                        icon: Icons.flag_outlined,
                        label: 'Report',
                        onTap: () => _showReportDialog(c),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Nested replies + expand/collapse button
          if (hasReplies) ...[
            if (isExpanded)
              Container(
                margin: const EdgeInsets.only(left: 10),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: AppColor.primary.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                ),
                child: Column(
                  children: c.replies
                      .map((r) => _commentTile(context, r, depth: depth + 1))
                      .toList(),
                ),
              ),
            VS(6),
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => controller.toggleReplies(c.id),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(
                  color: AppColor.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColor.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Center(
                  child: Text(
                    isExpanded
                        ? 'Hide replies'
                        : 'View more replies (${c.replies.length})',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColor.primary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _iconBtn({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(icon, size: 17, color: color),
      ),
    );
  }

  Widget _textAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppColor.textGrey),
            const SizedBox(width: 4),
            Text(label, style: AppText.captionSm.copyWith(fontSize: 11.5)),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(QuestionComment c) {
    final ctrl = TextEditingController(text: c.body);
    Get.dialog(
      AlertDialog(
        title: const Text('Edit Comment'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          maxLength: 500,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColor.primary),
            onPressed: () async {
              final ok = await controller.editComment(c.id, ctrl.text);
              if (ok) Get.back();
            },
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(QuestionComment c) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Comment'),
        content: const Text(
          'Are you sure you want to delete this comment and its replies?',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Get.back();
              controller.deleteComment(c.id);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showReportDialog(QuestionComment c) {
    const reasons = [
      'Spam or misleading',
      'Abusive or hateful',
      'Harassment',
      'Off-topic',
    ];
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColor.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Report Comment',
                style: AppText.h3.copyWith(fontWeight: FontWeight.w800)),
            VS(10),
            ...reasons.map((r) => ListTile(
                  leading: const Icon(Icons.flag_outlined, color: Colors.orange),
                  title: Text(r, style: AppText.bodySm),
                  onTap: () {
                    Get.back();
                    controller.reportComment(c.id, r);
                  },
                )),
          ],
        ),
      ),
    );
  }
}
