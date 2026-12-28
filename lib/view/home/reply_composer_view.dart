import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:opinion_easy/controller/comment_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/btn_widget.dart';
import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:opinion_easy/data/model/comment_model.dart';

class ReplyComposerView extends StatefulWidget {
  final QuestionComment parentComment;

  const ReplyComposerView({
    super.key,
    required this.parentComment,
  });

  @override
  State<ReplyComposerView> createState() => _ReplyComposerViewState();
}

class _ReplyComposerViewState extends State<ReplyComposerView> {
  final CommentController _controller = Get.find<CommentController>();
  final TextEditingController _textCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  File? _selectedImage;
  bool _showEmojis = false;
  int _charCount = 0;

  static const _quickEmojis = [
    '👍',
    '🔥',
    '❤️',
    '👏',
    '🇮🇳',
    '😂',
    '🙌',
    '💯',
    '🙏',
    '🤔',
    '😮',
    '🎯',
  ];

  @override
  void initState() {
    super.initState();
    _textCtrl.addListener(() {
      setState(() => _charCount = _textCtrl.text.length);
    });
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
      maxWidth: 1200,
    );
    if (picked != null) {
      setState(() => _selectedImage = File(picked.path));
    }
  }

  Future<void> _submit() async {
    if (_textCtrl.text.trim().isEmpty) return;
    final ok = await _controller.postComment(
      questionId: widget.parentComment.questionId,
      body: _textCtrl.text.trim(),
      parentId: widget.parentComment.id,
      imageFile: _selectedImage,
    );
    if (ok && mounted) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final parent = widget.parentComment;

    return Scaffold(
      backgroundColor: AppColor.scaffold,
      appBar: const CustomAppBar(
        title: 'Reply to Comment',
        showBackButton: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            children: [
              // ── Parent Comment Preview ──
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColor.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColor.borderFaint),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor:
                          AppColor.primary.withValues(alpha: 0.18),
                      child: ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: parent.userAvatar ?? '',
                          width: 36,
                          height: 36,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => Text(
                            parent.userName.isNotEmpty
                                ? parent.userName[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              color: AppColor.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    HS(10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                parent.userName,
                                style: AppText.bodySm
                                    .copyWith(fontWeight: FontWeight.w700),
                              ),
                              HS(6),
                              Text(parent.timeAgo, style: AppText.captionSm),
                            ],
                          ),
                          VS(4),
                          Container(
                            padding: const EdgeInsets.only(left: 10),
                            decoration: const BoxDecoration(
                              border: Border(
                                left: BorderSide(
                                    color: AppColor.primary, width: 2),
                              ),
                            ),
                            child: Text(parent.body, style: AppText.bodySm),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              VS(14),

              // ── Reply Input Box ──
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColor.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColor.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _textCtrl,
                          maxLength: 500,
                          maxLines: null,
                          expands: true,
                          autofocus: true,
                          style: AppText.body,
                          decoration: InputDecoration(
                            hintText: 'Write your reply...',
                            hintStyle: AppText.caption,
                            border: InputBorder.none,
                            counterText: '',
                          ),
                        ),
                      ),
                      if (_selectedImage != null) ...[
                        VS(8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  _selectedImage!,
                                  width: 110,
                                  height: 90,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _selectedImage = null),
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      color: Colors.black87,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              if (_showEmojis) ...[
                VS(10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColor.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColor.borderFaint),
                  ),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    children: _quickEmojis
                        .map((e) => GestureDetector(
                              onTap: () {
                                _textCtrl.text = '${_textCtrl.text}$e';
                                _textCtrl.selection =
                                    TextSelection.fromPosition(
                                  TextPosition(offset: _textCtrl.text.length),
                                );
                              },
                              child: Text(e,
                                  style: const TextStyle(fontSize: 22)),
                            ))
                        .toList(),
                  ),
                ),
              ],
              VS(10),

              // ── Toolbar: Image | Emoji | Counter ──
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.image_outlined, color: AppColor.textGrey),
                    onPressed: _pickImage,
                    tooltip: 'Attach image',
                  ),
                  IconButton(
                    icon: Icon(
                      _showEmojis
                          ? Icons.keyboard_alt_outlined
                          : Icons.emoji_emotions_outlined,
                      color: _showEmojis ? AppColor.primary : AppColor.textGrey,
                    ),
                    onPressed: () =>
                        setState(() => _showEmojis = !_showEmojis),
                    tooltip: 'Emojis',
                  ),
                  const Spacer(),
                  Text('$_charCount/500', style: AppText.captionSm),
                ],
              ),
              VS(8),

              Obx(() => PrimaryBtnWidget(
                    name: _controller.isPosting.value ? 'Posting...' : 'Reply',
                    onTap: _controller.isPosting.value ? () {} : _submit,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
