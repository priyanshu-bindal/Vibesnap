import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/comment_model.dart';
import '../bloc/comment_bloc.dart';
import '../bloc/comment_event.dart';
import '../bloc/comment_state.dart';

class CommentBottomSheet extends StatefulWidget {
  final String postId;

  const CommentBottomSheet({super.key, required this.postId});

  @override
  State<CommentBottomSheet> createState() => _CommentBottomSheetState();
}

class _CommentBottomSheetState extends State<CommentBottomSheet> {
  late CommentBloc _commentBloc;
  final TextEditingController _commentController = TextEditingController();
  final PagingController<String?, CommentModel> _pagingController = PagingController(firstPageKey: null);

  @override
  void initState() {
    super.initState();
    _commentBloc = CommentBloc(apiClient: GetIt.I<ApiClient>());
    
    _pagingController.addPageRequestListener((pageKey) {
      if (pageKey == null) {
        _commentBloc.add(FetchCommentsEvent(postId: widget.postId));
      } else {
        _commentBloc.add(LoadMoreCommentsEvent(postId: widget.postId));
      }
    });
  }

  @override
  void dispose() {
    _commentBloc.close();
    _commentController.dispose();
    _pagingController.dispose();
    super.dispose();
  }

  void _postComment() {
    if (_commentController.text.trim().isEmpty) return;
    
    _commentBloc.add(AddCommentEvent(
      postId: widget.postId,
      body: _commentController.text.trim(),
    ));
    _commentController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _commentBloc,
      child: BlocListener<CommentBloc, CommentState>(
        listener: (context, state) {
          if (state is CommentLoaded) {
            _pagingController.value = PagingState(
              nextPageKey: state.nextCursor,
              error: null,
              itemList: state.comments,
            );
          } else if (state is CommentError) {
            _pagingController.error = state.message;
          }
        },
        child: Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Text('Comments', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const Divider(),
              Expanded(
                child: PagedListView<String?, CommentModel>(
                  pagingController: _pagingController,
                  builderDelegate: PagedChildBuilderDelegate<CommentModel>(
                    itemBuilder: (context, comment, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                              child: Text(comment.user.username[0].toUpperCase(), style: const TextStyle(fontSize: 12)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  RichText(
                                    text: TextSpan(
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13),
                                      children: [
                                        TextSpan(text: '${comment.user.username} ', style: const TextStyle(fontWeight: FontWeight.bold)),
                                        TextSpan(text: comment.body),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Reply',
                                    style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                  if (comment.replies.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text('View ${comment.replies.length} replies', style: const TextStyle(color: AppColors.brandPurple, fontSize: 12, fontWeight: FontWeight.bold)),
                                  ]
                                ],
                              ),
                            ),
                            const Icon(Icons.favorite_border, size: 16, color: Colors.grey),
                          ],
                        ),
                      );
                    },
                    firstPageProgressIndicatorBuilder: (_) => const Center(child: CircularProgressIndicator()),
                  ),
                ),
              ),
              // Input field
              SafeArea(
                child: Container(
                  padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 8,
                    bottom: MediaQuery.of(context).viewInsets.bottom + 8,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    border: Border(top: BorderSide(color: Colors.grey[200]!)),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                        child: const Icon(Icons.person, size: 16),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          decoration: const InputDecoration(
                            hintText: 'Add a comment...',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _postComment,
                        child: const Text('Post', style: TextStyle(color: AppColors.brandPurple, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
