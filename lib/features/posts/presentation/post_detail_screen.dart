import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/error_widget.dart';
import '../controllers/post_controller.dart';
import '../widgets/post_card.dart';
import '../widgets/comment_card.dart';
import '../../auth/controllers/auth_controller.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  final String postId;

  const PostDetailScreen({super.key, required this.postId});

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  final _commentController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _commentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) return;

    if (_commentController.text.length > AppConstants.maxCommentLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Le commentaire ne peut pas dépasser ${AppConstants.maxCommentLength} caractères'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final currentUser = ref.read(currentUserProvider);
    final currentUserProfile = ref.read(currentUserProfileProvider).value;

    if (currentUser == null) return;

    await ref.read(postControllerProvider.notifier).addComment(
      postId: widget.postId,
      authorId: currentUser.uid,
      authorName: currentUserProfile?.displayName ?? currentUser.displayName ?? 'Utilisateur',
      authorPhotoUrl: currentUserProfile?.photoUrl ?? currentUser.photoURL,
      content: _commentController.text.trim(),
    );

    final state = ref.read(postControllerProvider);
    if (state.successMessage != null && mounted) {
      _commentController.clear();
      FocusScope.of(context).unfocus();
      
      // Scroll to bottom to show new comment
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    } else if (state.error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.error!),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final postAsync = ref.watch(postProvider(widget.postId));
    final commentsAsync = ref.watch(postCommentsProvider(widget.postId));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Publication'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: postAsync.when(
        data: (post) {
          if (post == null) {
            return const ErrorDisplayWidget(
              message: 'Publication introuvable',
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    // Post
                    PostCard(post: post),
                    
                    const SizedBox(height: 8),
                    
                    // Comments section
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      color: isDark ? AppColors.surfaceDark : AppColors.backgroundLight,
                      child: Row(
                        children: [
                          const Icon(Icons.comment, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Commentaires',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Comments list
                    commentsAsync.when(
                      data: (comments) {
                        if (comments.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(32),
                            child: EmptyStateWidget(
                              message: 'Aucun commentaire',
                              subtitle: 'Soyez le premier à commenter',
                              icon: Icons.comment_outlined,
                            ),
                          );
                        }

                        return ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: comments.length,
                          separatorBuilder: (context, index) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            return CommentCard(comment: comments[index]);
                          },
                        );
                      },
                      loading: () => const Padding(
                        padding: EdgeInsets.all(32),
                        child: LoadingWidget(message: 'Chargement des commentaires...'),
                      ),
                      error: (error, stack) => Padding(
                        padding: const EdgeInsets.all(32),
                        child: ErrorDisplayWidget(
                          message: error.toString(),
                          onRetry: () => ref.invalidate(postCommentsProvider(widget.postId)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Comment input
              Container(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 8,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 8,
                ),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : AppColors.white,
                  border: Border(
                    top: BorderSide(
                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        decoration: InputDecoration(
                          hintText: 'Ajouter un commentaire...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide(
                              color: isDark ? AppColors.borderDark : AppColors.borderLight,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                        maxLines: null,
                        maxLength: AppConstants.maxCommentLength,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _addComment(),
                        buildCounter: (context, {required currentLength, required isFocused, maxLength}) {
                          return null; // Hide counter
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.send),
                      color: AppColors.primary,
                      onPressed: _addComment,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const LoadingWidget(message: 'Chargement...'),
        error: (error, stack) => ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(postProvider(widget.postId)),
        ),
      ),
    );
  }
}