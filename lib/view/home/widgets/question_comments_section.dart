import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:opinion_easy/controller/comment_controller.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:opinion_easy/data/model/comment_model.dart';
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
  final FocusNode _commentFocusNode = FocusNode();
  final ImagePicker _picker = ImagePicker();
  QuestionComment? _editingComment;
  QuestionComment? _replyingTo;
  File? _selectedImage;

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

  void _startEditing(QuestionComment c) {
    setState(() {
      _replyingTo = null;
      _selectedImage = null;
      _editingComment = c;
    });
    _commentCtrl.value = TextEditingValue(
      text: c.body,
      selection: TextSelection.collapsed(offset: c.body.length),
    );
    _commentFocusNode.requestFocus();
  }

  void _startReplying(QuestionComment c) {
    final mention = '@${c.userName.replaceAll(' ', '')} ';
    setState(() {
      _editingComment = null;
      _replyingTo = c;
    });
    _commentCtrl.value = TextEditingValue(
      text: mention,
      selection: TextSelection.collapsed(offset: mention.length),
    );
    _commentFocusNode.requestFocus();
  }

  void _cancelComposerMode() {
    setState(() {
      _editingComment = null;
      _replyingTo = null;
      _selectedImage = null;
    });
    _commentCtrl.clear();
    _commentFocusNode.unfocus();
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
      maxWidth: 1200,
    );
    if (picked != null && mounted) {
      setState(() => _selectedImage = File(picked.path));
    }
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
      _editingComment = null;
      _replyingTo = null;
      _selectedImage = null;
      _commentCtrl.clear();
      controller.loadComments(widget.questionId);
    }
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  Future<void> _sendComment() async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;

    if (_editingComment != null) {
      final editing = _editingComment!;
      final ok = await controller.editComment(editing.id, text);
      if (ok && mounted) _cancelComposerMode();
      return;
    }

    final ok = await controller.postComment(
      questionId: widget.questionId,
      body: text,
      parentId: _replyingTo?.id,
      imageFile: _selectedImage,
    );
    if (ok && mounted) _cancelComposerMode();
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
          Obx(() => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.chat_bubble_rounded,
                          size: 17, color: AppColor.primary),
                      HS(8),
                      Text(
                        'Comments (${controller.totalComments.value})',
                        style: AppText.body.copyWith(
                          color: AppColor.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  VS(8),
                  Container(
                    height: 2.5,
                    width: 132,
                    decoration: BoxDecoration(
                      color: AppColor.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              )),
          VS(14),

          // ── Inline Composer Status Bar (Replying to / Editing) ──
          if (_replyingTo != null || _editingComment != null) ...[
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              decoration: BoxDecoration(
                color: AppColor.cardAlt,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColor.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    _editingComment != null
                        ? Icons.edit_outlined
                        : Icons.reply_rounded,
                    size: 15,
                    color: AppColor.primary,
                  ),
                  HS(8),
                  Expanded(
                    child: Text(
                      _editingComment != null
                          ? 'Editing comment'
                          : 'Replying to ${_replyingTo!.userName}',
                      style: AppText.captionSm.copyWith(
                        color: AppColor.textWhite,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _cancelComposerMode,
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: Icon(
                        Icons.close_rounded,
                        size: 17,
                        color: AppColor.textGrey,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            VS(8),
          ],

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
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    child: Text(
                      emoji,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          VS(8),

          // ── Selected Image Preview ──
          if (_selectedImage != null) ...[
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    _selectedImage!,
                    width: 84,
                    height: 66,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 3,
                  right: 3,
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedImage = null),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.black87,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            VS(8),
          ],

          // ── Add Comment / Reply Input ──
          Row(
            children: [
              if (_editingComment == null)
                InkWell(
                  onTap: _pickImage,
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 19,
                        backgroundColor:
                            AppColor.primary.withValues(alpha: 0.16),
                        child: ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: profileAvatar ?? '',
                            width: 38,
                            height: 38,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => const Icon(
                              Icons.add_rounded,
                              size: 20,
                              color: AppColor.primary,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: AppColor.primary,
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: AppColor.card, width: 1.5),
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            size: 10,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                CircleAvatar(
                  radius: 19,
                  backgroundColor: AppColor.primary.withValues(alpha: 0.16),
                  child: ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: profileAvatar ?? '',
                      width: 38,
                      height: 38,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => const Icon(
                        Icons.person_rounded,
                        size: 19,
                        color: AppColor.primary,
                      ),
                    ),
                  ),
                ),
              HS(10),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColor.cardAlt,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: (_editingComment != null || _replyingTo != null)
                          ? AppColor.primary.withValues(alpha: 0.65)
                          : AppColor.borderFaint,
                    ),
                  ),
                  child: TextField(
                    controller: _commentCtrl,
                    focusNode: _commentFocusNode,
                    style: AppText.bodySm,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendComment(),
                    decoration: InputDecoration(
                      hintText: _editingComment != null
                          ? 'Edit your comment...'
                          : (_replyingTo != null
                              ? 'Reply to ${_replyingTo!.userName}...'
                              : 'Add a comment...'),
                      hintStyle: AppText.captionSm,
                      filled: false,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 11),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
              ),
              HS(8),
              Obx(() => InkWell(
                    onTap: controller.isPosting.value ? null : _sendComment,
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      width: 44,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColor.primary,
                        borderRadius: BorderRadius.circular(19),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.primary.withValues(alpha: 0.35),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: controller.isPosting.value
                          ? const Center(
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                            )
                          : Icon(
                              _editingComment != null
                                  ? Icons.check_rounded
                                  : Icons.arrow_upward_rounded,
                              size: 20,
                              color: Colors.white,
                            ),
                    ),
                  )),
            ],
          ),
          VS(12),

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
        left: depth > 0 ? 14 : 0,
        top: 10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: depth > 0
                  ? AppColor.cardAlt.withValues(alpha: 0.45)
                  : AppColor.cardAlt.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: depth > 0
                    ? AppColor.primary.withValues(alpha: 0.14)
                    : AppColor.borderFaint,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar
                CircleAvatar(
                  radius: depth > 0 ? 15 : 17,
                  backgroundColor: AppColor.primary.withValues(alpha: 0.16),
                  child: ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: c.userAvatar ?? '',
                      width: depth > 0 ? 30 : 34,
                      height: depth > 0 ? 30 : 34,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Text(
                        c.userName.isNotEmpty
                            ? c.userName[0].toUpperCase()
                            : 'U',
                        style: TextStyle(
                          fontSize: depth > 0 ? 11 : 13,
                          color: AppColor.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                HS(10),

                // Content column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Name | You badge | Time | Edited | Menu
                      Row(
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
                          if (c.isOwner) ...[
                            HS(6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: AppColor.primary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'You',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                          HS(6),
                          Text(
                            '· ${c.timeAgo}${c.isEdited ? " · Edited" : ""}',
                            style: AppText.captionSm.copyWith(fontSize: 11),
                          ),
                          const Spacer(),
                          if (c.isOwner)
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: PopupMenuButton<String>(
                                icon: Icon(Icons.more_vert_rounded,
                                    size: 16, color: AppColor.textGrey),
                                padding: EdgeInsets.zero,
                                onSelected: (val) {
                                  if (val == 'edit') _startEditing(c);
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
                                            style:
                                                TextStyle(color: Colors.red)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      VS(4),

                      // Comment body
                      Text(
                        c.body,
                        style: AppText.bodySm.copyWith(height: 1.38),
                      ),

                      // Optional attached image
                      if (c.image != null && c.image!.isNotEmpty) ...[
                        VS(8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: CachedNetworkImage(
                            imageUrl: c.image!,
                            height: 150,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                      VS(10),

                      // Actions: Upvote | Score | Downvote | Reply | Share | Report
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _iconBtn(
                                icon: c.userVote == 1
                                    ? Icons.arrow_upward_rounded
                                    : Icons.arrow_upward_outlined,
                                color: c.userVote == 1
                                    ? AppColor.green
                                    : AppColor.textGrey,
                                onTap: () => controller.voteComment(c.id, 1),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 2),
                                child: Text(
                                  '${c.score}',
                                  style: AppText.captionSm.copyWith(
                                    fontSize: 12,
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
                                icon: c.userVote == -1
                                    ? Icons.arrow_downward_rounded
                                    : Icons.arrow_downward_outlined,
                                color: c.userVote == -1
                                    ? AppColor.red
                                    : AppColor.textGrey,
                                onTap: () => controller.voteComment(c.id, -1),
                              ),
                            ],
                          ),
                          _textAction(
                            icon: Icons.mode_comment_outlined,
                            label: 'Reply',
                            onTap: () => _startReplying(c),
                          ),
                          if (c.isOwner)
                            _textAction(
                              icon: Icons.edit_outlined,
                              label: 'Edit',
                              onTap: () => _startEditing(c),
                            ),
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
              ],
            ),
          ),

          // Nested replies + expand/collapse button
          if (hasReplies) ...[
            if (isExpanded)
              Container(
                margin: const EdgeInsets.only(left: 16),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: AppColor.primary.withValues(alpha: 0.4),
                      width: 1.8,
                    ),
                  ),
                ),
                child: Column(
                  children: c.replies
                      .map((r) => _commentTile(context, r, depth: depth + 1))
                      .toList(),
                ),
              ),
            VS(8),
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => controller.toggleReplies(c.id),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: AppColor.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColor.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: AppColor.primary,
                    ),
                    HS(4),
                    Text(
                      isExpanded
                          ? 'Hide replies'
                          : 'View more replies (${c.replies.length})',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColor.primary,
                      ),
                    ),
                  ],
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
