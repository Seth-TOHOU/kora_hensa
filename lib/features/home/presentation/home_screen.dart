import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/error_widget.dart';
import '../../posts/controllers/post_controller.dart';
import '../../posts/widgets/post_card.dart';
import '../../auth/controllers/auth_controller.dart';



class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final currentUserProfile = ref.watch(currentUserProfileProvider);
    final feedPosts = ref.watch(feedPostsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.school,
                size: 20,
                color: AppColors.white,
              ),
            ),
            const SizedBox(width: 12),
            const Text('Kora'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Recherche à venir')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Implement notifications
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notifications à venir')),
              );
            },
          ),
          IconButton(
            icon: CircleAvatar(
              radius: 16,
              backgroundImage: currentUserProfile.value?.photoUrl != null
                  ? NetworkImage(currentUserProfile.value!.photoUrl!)
                  : null,
              child: currentUserProfile.value?.photoUrl == null
                  ? const Icon(Icons.person, size: 20)
                  : null,
            ),
            onPressed: () {
              if (currentUser != null) {
                context.push(AppRoutes.profilePath(currentUser.uid));
              }
            },
          ),
        ],
      ),
      body: feedPosts.when(
        data: (posts) {
          if (posts.isEmpty) {
            return EmptyStateWidget(
              message: 'Aucune publication',
              subtitle: 'Soyez le premier à publier quelque chose !',
              icon: Icons.post_add,
              onAction: () => context.push(AppRoutes.createPost),
              actionLabel: 'Créer une publication',
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(feedPostsProvider);
            },
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: posts.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                if (index >= posts.length) {
                  return const SizedBox.shrink();
                }
                return PostCard(post: posts[index]);
              },
            ),
          );
        },
        loading: () => const LoadingWidget(message: 'Chargement du fil...'),
        error: (error, stack) => ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(feedPostsProvider),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.createPost),
        child: const Icon(Icons.add),
      ),
    );
  }
}