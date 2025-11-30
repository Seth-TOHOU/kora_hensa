import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/providers/providers.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../auth/repositories/user_repository.dart';
import '../../posts/controllers/post_controller.dart';
import '../../posts/widgets/post_card.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  final String userId;

  const ProfileScreen({super.key, required this.userId});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Color _getLevelColor(String level) {
    switch (level) {
      case 'L1':
        return AppColors.levelL1;
      case 'L2':
        return AppColors.levelL2;
      case 'L3':
        return AppColors.levelL3;
      default:
        return AppColors.primary;
    }
  }

  Future<void> _followUser(String targetUserId) async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return;

    final userRepository = ref.read(userRepositoryProvider);
    await userRepository.followUser(currentUser.uid, targetUserId);
  }

  Future<void> _unfollowUser(String targetUserId) async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return;

    final userRepository = ref.read(userRepositoryProvider);
    await userRepository.unfollowUser(currentUser.uid, targetUserId);
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final isOwnProfile = currentUser?.uid == widget.userId;
    
    // Stream du profil utilisateur
    final userProfileStream = ref.watch(
      StreamProvider.autoDispose((ref) {
        final userRepository = ref.watch(userRepositoryProvider);
        return userRepository.userStream(widget.userId);
      }),
    );

    // Posts de l'utilisateur
    final userPosts = ref.watch(userPostsProvider(widget.userId));

    return userProfileStream.when(
      data: (userProfile) {
        if (userProfile == null) {
          return const Scaffold(
            body: ErrorDisplayWidget(message: 'Utilisateur introuvable'),
          );
        }

        final isFollowing = currentUser != null && 
            userProfile.followersIds.contains(currentUser.uid);

        return Scaffold(
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverAppBar(
                  expandedHeight: 200,
                  floating: false,
                  pinned: true,
                  actions: [
                    if (isOwnProfile)
                      IconButton(
                        icon: const Icon(Icons.settings),
                        onPressed: () => context.push(AppRoutes.settings),
                      ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: AppColors.primaryGradient,
                      ),
                    ),
                  ),
                ),
              ];
            },
            body: CustomScrollView(
              slivers: [
                // Profile header
                SliverToBoxAdapter(
                  child: Transform.translate(
                    offset: const Offset(0, -40),
                    child: Column(
                      children: [
                        // Avatar
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Theme.of(context).scaffoldBackgroundColor,
                              width: 4,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 60,
                            backgroundImage: userProfile.photoUrl != null
                                ? CachedNetworkImageProvider(userProfile.photoUrl!)
                                : null,
                            child: userProfile.photoUrl == null
                                ? Text(
                                    userProfile.displayName[0].toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 40,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Name and level
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            children: [
                              Text(
                                userProfile.displayName,
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _getLevelColor(userProfile.universityLevel).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.school,
                                      size: 16,
                                      color: _getLevelColor(userProfile.universityLevel),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Licence ${userProfile.universityLevel}',
                                      style: TextStyle(
                                        color: _getLevelColor(userProfile.universityLevel),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Bio
                        if (userProfile.bio != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              userProfile.bio!,
                              style: Theme.of(context).textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        const SizedBox(height: 16),

                        // Stats
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _StatColumn(
                                label: 'Publications',
                                value: userPosts.value?.length.toString() ?? '0',
                              ),
                              _StatColumn(
                                label: 'Abonnés',
                                value: '${userProfile.followersIds.length}',
                              ),
                              _StatColumn(
                                label: 'Abonnements',
                                value: '${userProfile.followingIds.length}',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Action buttons
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: isOwnProfile
                              ? SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    onPressed: () => context.push(AppRoutes.editProfile),
                                    icon: const Icon(Icons.edit),
                                    label: const Text('Modifier le profil'),
                                  ),
                                )
                              : Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () async {
                                          if (isFollowing) {
                                            await _unfollowUser(widget.userId);
                                          } else {
                                            await _followUser(widget.userId);
                                          }
                                        },
                                        icon: Icon(isFollowing ? Icons.person_remove : Icons.person_add),
                                        label: Text(isFollowing ? 'Ne plus suivre' : 'Suivre'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: isFollowing ? AppColors.grey : AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    OutlinedButton(
                                      onPressed: () {
                                        // TODO: Start conversation
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Message à venir')),
                                        );
                                      },
                                      child: const Icon(Icons.message),
                                    ),
                                  ],
                                ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),

                // Tabs
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverAppBarDelegate(
                    TabBar(
                      controller: _tabController,
                      indicatorColor: AppColors.primary,
                      labelColor: AppColors.primary,
                      tabs: const [
                        Tab(icon: Icon(Icons.grid_on), text: 'Publications'),
                        Tab(icon: Icon(Icons.bookmark), text: 'Favoris'),
                      ],
                    ),
                  ),
                ),

                // Tab content
                SliverFillRemaining(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // Posts
                      userPosts.when(
                        data: (posts) {
                          if (posts.isEmpty) {
                            return EmptyStateWidget(
                              message: isOwnProfile
                                  ? 'Aucune publication'
                                  : '${userProfile.displayName} n\'a pas encore publié',
                              subtitle: isOwnProfile
                                  ? 'Commencez à partager avec votre communauté'
                                  : null,
                              icon: Icons.post_add,
                              onAction: isOwnProfile
                                  ? () => context.push(AppRoutes.createPost)
                                  : null,
                              actionLabel: isOwnProfile ? 'Créer une publication' : null,
                            );
                          }

                          return ListView.separated(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: posts.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              return PostCard(post: posts[index]);
                            },
                          );
                        },
                        loading: () => const LoadingWidget(message: 'Chargement...'),
                        error: (error, stack) => ErrorDisplayWidget(
                          message: error.toString(),
                          onRetry: () => ref.invalidate(userPostsProvider(widget.userId)),
                        ),
                      ),

                      // Favorites (placeholder)
                      const EmptyStateWidget(
                        message: 'Favoris à venir',
                        subtitle: 'Cette fonctionnalité sera bientôt disponible',
                        icon: Icons.bookmark_border,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        body: LoadingWidget(message: 'Chargement du profil...'),
      ),
      error: (error, stack) => Scaffold(
        body: ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(StreamProvider.autoDispose((ref) {
            final userRepository = ref.watch(userRepositoryProvider);
            return userRepository.userStream(widget.userId);
          })),
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;

  const _StatColumn({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}