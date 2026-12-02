import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/creds_api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/app_rem.dart';
import '../../../shared/widgets/app_rating_badge.dart';
import '../../../shared/widgets/app_tag_pill.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../home/models/home_feed_item.dart';

class _CommentItem {
  final String initials;
  final String? avatarUrl;
  final String author;
  final String timeAgo;
  final String body;
  final bool isLiked;

  const _CommentItem({
    required this.initials,
    this.avatarUrl,
    required this.author,
    required this.timeAgo,
    required this.body,
    this.isLiked = false,
  });

  factory _CommentItem.fromApi(CredsFeedComment dto) {
    final dt = dto.createdAt?.toLocal();
    var timeLabel = 'Just now';
    if (dt != null) {
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes >= 1 && diff.inMinutes < 60) {
        timeLabel = '${diff.inMinutes}m';
      } else if (diff.inHours >= 1 && diff.inHours < 24) {
        timeLabel = '${diff.inHours}h';
      } else if (diff.inDays >= 1) {
        timeLabel = '${diff.inDays} day';
      }
    }
    return _CommentItem(
      initials: dto.authorInitials,
      avatarUrl: dto.authorAvatarUrl,
      author: dto.authorName,
      timeAgo: timeLabel,
      body: dto.content,
    );
  }

  _CommentItem copyWith({bool? isLiked}) {
    return _CommentItem(
      initials: initials,
      avatarUrl: avatarUrl,
      author: author,
      timeAgo: timeAgo,
      body: body,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}

/// Modal bottom sheet de detalle de reseña y comentarios (`06 Detalle del lugar/05.png`),
/// conectado a `GET / POST /v1/feed/{targetType}/{targetId}/comments`.
class PostCommentsSheet extends StatefulWidget {
  final HomeFeedItem item;
  final String currentUserInitials;
  final String currentUserName;

  const PostCommentsSheet({
    super.key,
    required this.item,
    this.currentUserInitials = 'ET',
    this.currentUserName = 'Elena Torres',
  });

  /// Abre el modal y retorna cuántos comentarios nuevos agregó el usuario.
  static Future<int> show(
    BuildContext context, {
    required HomeFeedItem item,
    String currentUserInitials = 'ET',
    String currentUserName = 'Elena Torres',
  }) async {
    final added = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.92,
        child: PostCommentsSheet(
          item: item,
          currentUserInitials: currentUserInitials,
          currentUserName: currentUserName,
        ),
      ),
    );
    return added ?? 0;
  }

  @override
  State<PostCommentsSheet> createState() => _PostCommentsSheetState();
}

class _PostCommentsSheetState extends State<PostCommentsSheet> {
  final TextEditingController _commentController = TextEditingController();
  bool _isExpanded = false;
  bool _isLoading = false;
  bool _isSending = false;
  int _addedCount = 0;
  late bool _postLiked;
  late int _likesCount;
  late List<_CommentItem> _comments;

  static const List<_CommentItem> _sampleComments = [
    _CommentItem(
      initials: 'ML',
      author: 'Mario Luque',
      timeAgo: '1 day',
      body: 'Excellent place',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _postLiked = widget.item.isLiked;
    _likesCount = widget.item.likesCount;
    _comments = List<_CommentItem>.from(_sampleComments);
    if (CredsApiService.instance.hasSession) {
      _loadComments();
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    setState(() => _isLoading = true);
    try {
      final apiComments = await CredsApiService.instance.getFeedComments(
        targetType: widget.item.targetType,
        targetId: widget.item.id,
      );
      if (!mounted) return;
      setState(() {
        _comments = apiComments.map(_CommentItem.fromApi).toList();
        _isLoading = false;
      });
    } on CredsApiException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (!e.isNetworkOrOfflineError) {
        AppFeedback.showError(context, e.message);
      }
    }
  }

  Future<void> _togglePostLike() async {
    final next = !_postLiked;
    setState(() {
      _postLiked = next;
      _likesCount += next ? 1 : -1;
    });
    if (!CredsApiService.instance.hasSession) return;
    try {
      if (next) {
        await CredsApiService.instance.likeFeedItem(
          targetType: widget.item.targetType,
          targetId: widget.item.id,
        );
      } else {
        await CredsApiService.instance.unlikeFeedItem(
          targetType: widget.item.targetType,
          targetId: widget.item.id,
        );
      }
    } on CredsApiException catch (e) {
      if (!e.isNetworkOrOfflineError && mounted) {
        setState(() {
          _postLiked = !next;
          _likesCount += next ? -1 : 1;
        });
      }
    }
  }

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty || _isSending) return;

    if (!CredsApiService.instance.hasSession) {
      setState(() {
        _comments = [
          ..._comments,
          _CommentItem(
            initials: widget.currentUserInitials,
            author: widget.currentUserName,
            timeAgo: 'Just now',
            body: text,
          ),
        ];
        _addedCount++;
        _commentController.clear();
      });
      return;
    }

    setState(() => _isSending = true);
    try {
      final created = await CredsApiService.instance.addFeedComment(
        targetType: widget.item.targetType,
        targetId: widget.item.id,
        content: text,
      );
      if (!mounted) return;
      setState(() {
        _comments = [..._comments, _CommentItem.fromApi(created)];
        _addedCount++;
        _isSending = false;
        _commentController.clear();
      });
    } on CredsApiException catch (e) {
      if (!mounted) return;
      if (e.isNetworkOrOfflineError &&
          CredsApiService.instance.offlineFallbackEnabled) {
        setState(() {
          _comments = [
            ..._comments,
            _CommentItem(
              initials: widget.currentUserInitials,
              author: widget.currentUserName,
              timeAgo: 'Just now',
              body: text,
            ),
          ];
          _addedCount++;
          _isSending = false;
          _commentController.clear();
        });
        return;
      }
      setState(() => _isSending = false);
      AppFeedback.showError(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pop(_addedCount);
        }
      },
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              SizedBox(height: 0.625.rem),
              Container(
                width: 2.5.rem,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(1.5.rem, 0.25.rem, 1.0.rem, 0),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(_addedCount),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textPrimary,
                      size: 22,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 1.5.rem),
                  children: [
                    Row(
                      children: [
                        UserAvatar(
                          size: 3.25.rem,
                          initials: item.authorInitials,
                          photoUrl: item.authorAvatarUrl,
                        ),
                        SizedBox(width: 0.75.rem),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              style: GoogleFonts.poppins(
                                fontSize: 0.9375.rem,
                                color: AppColors.textPrimary,
                              ),
                              children: [
                                TextSpan(
                                  text: '${item.authorName} ',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(text: '${item.actionVerb} '),
                                TextSpan(
                                  text: item.placeName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (item.rating > 0)
                          AppRatingBadge(rating: item.rating),
                      ],
                    ),
                    SizedBox(height: 0.75.rem),
                    Wrap(
                      spacing: 0.375.rem,
                      runSpacing: 0.375.rem,
                      children: item.tags
                          .map((tag) => AppTagPill(label: tag))
                          .toList(),
                    ),
                    SizedBox(height: 0.75.rem),
                    GestureDetector(
                      onTap: () => setState(() => _isExpanded = !_isExpanded),
                      child: RichText(
                        maxLines: _isExpanded ? null : 2,
                        overflow: _isExpanded
                            ? TextOverflow.visible
                            : TextOverflow.ellipsis,
                        text: TextSpan(
                          style: GoogleFonts.poppins(
                            fontSize: 0.8125.rem,
                            color: AppColors.textPrimary,
                            height: 1.4,
                          ),
                          children: [
                            const TextSpan(
                              text: 'Notes: ',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            TextSpan(text: '${item.notes} '),
                            TextSpan(
                              text: _isExpanded ? 'See less' : 'See more',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 0.375.rem),
                    RichText(
                      text: TextSpan(
                        style: GoogleFonts.poppins(
                          fontSize: 0.8125.rem,
                          color: AppColors.textPrimary,
                        ),
                        children: [
                          const TextSpan(
                            text: 'Activities: ',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: item.activitiesText),
                        ],
                      ),
                    ),
                    SizedBox(height: 0.75.rem),
                    SizedBox(
                      height: 5.5.rem,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: 3,
                        separatorBuilder: (_, _) => SizedBox(width: 0.5.rem),
                        itemBuilder: (_, _) => Container(
                          width: 7.5.rem,
                          decoration: BoxDecoration(
                            color: AppColors.inputSurface,
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(color: AppColors.border),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 0.75.rem),
                    Row(
                      children: [
                        InkWell(
                          onTap: _togglePostLike,
                          borderRadius: BorderRadius.circular(8.0),
                          child: Row(
                            children: [
                              Icon(
                                _postLiked
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 20,
                                color: _postLiked
                                    ? AppColors.error
                                    : AppColors.textPrimary,
                              ),
                              SizedBox(width: 0.375.rem),
                              Text(
                                '$_likesCount',
                                style: GoogleFonts.poppins(
                                  fontSize: 0.8125.rem,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 1.0.rem),
                        Row(
                          children: [
                            const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 19,
                              color: AppColors.textPrimary,
                            ),
                            SizedBox(width: 0.375.rem),
                            Text(
                              '${CredsApiService.instance.hasSession ? _comments.length : (item.commentsCount + _addedCount)}',
                              style: GoogleFonts.poppins(
                                fontSize: 0.8125.rem,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 1.0.rem),
                    Text(
                      item.timestampLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 0.8125.rem,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 0.75.rem),
                    if (_isLoading)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 1.5.rem),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryAction,
                          ),
                        ),
                      )
                    else
                      ..._comments.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final comment = entry.value;
                        return Padding(
                          padding: EdgeInsets.only(bottom: 1.0.rem),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              UserAvatar(
                                size: 2.25.rem,
                                initials: comment.initials,
                                photoUrl: comment.avatarUrl,
                              ),
                              SizedBox(width: 0.75.rem),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text.rich(
                                      TextSpan(
                                        style: GoogleFonts.poppins(
                                          fontSize: 0.8125.rem,
                                          color: AppColors.textPrimary,
                                        ),
                                        children: [
                                          TextSpan(
                                            text: '${comment.author}  ',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          TextSpan(
                                            text: comment.timeAgo,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 0.25.rem),
                                    Text(
                                      comment.body,
                                      style: GoogleFonts.poppins(
                                        fontSize: 0.875.rem,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    SizedBox(height: 0.25.rem),
                                    Text(
                                      'Reply',
                                      style: GoogleFonts.poppins(
                                        fontSize: 0.75.rem,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _comments[idx] = comment.copyWith(
                                      isLiked: !comment.isLiked,
                                    );
                                  });
                                },
                                icon: Icon(
                                  comment.isLiked
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 20,
                                  color: comment.isLiked
                                      ? AppColors.error
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.fromLTRB(
                  1.25.rem,
                  0.75.rem,
                  1.25.rem,
                  1.0.rem,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    UserAvatar(
                      size: 2.5.rem,
                      initials: widget.currentUserInitials,
                    ),
                    SizedBox(width: 0.75.rem),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 1.0.rem),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14.0),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _commentController,
                                textInputAction: TextInputAction.send,
                                onSubmitted: (_) => _submitComment(),
                                style: GoogleFonts.poppins(
                                  fontSize: 0.875.rem,
                                  color: AppColors.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Leave a comment',
                                  hintStyle: GoogleFonts.poppins(
                                    fontSize: 0.875.rem,
                                    color: AppColors.textSecondary,
                                  ),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Send',
                              onPressed: _isSending ? null : _submitComment,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(
                                Icons.send_outlined,
                                size: 20,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
