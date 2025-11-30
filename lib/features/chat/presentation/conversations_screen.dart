import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/error_widget.dart';
import '../controllers/chat_controller.dart';

class ConversationsScreen extends ConsumerWidget {
  const ConversationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    
    if (currentUser == null) {
      return const Scaffold(
        body: Center(
          child: Text('Vous devez être connecté'),
        ),
      );
    }

    final conversationsAsync = ref.watch(userConversationsProvider(currentUser.uid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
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
        ],
      ),
      body: conversationsAsync.when(
        data: (conversations) {
          if (conversations.isEmpty) {
            return const EmptyStateWidget(
              message: 'Aucune conversation',
              subtitle: 'Commencez à discuter avec vos camarades',
              icon: Icons.chat_bubble_outline,
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(userConversationsProvider(currentUser.uid));
            },
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: conversations.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final conversation = conversations[index];
                final otherUserName = conversation.getOtherParticipantName(currentUser.uid);
                final otherUserPhotoUrl = conversation.getOtherParticipantPhotoUrl(currentUser.uid);
                final unreadCount = conversation.getUnreadCount(currentUser.uid);
                final hasUnread = unreadCount > 0;

                timeago.setLocaleMessages('fr', timeago.FrMessages());

                return ListTile(
                  leading: Stack(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundImage: otherUserPhotoUrl != null
                            ? CachedNetworkImageProvider(otherUserPhotoUrl)
                            : null,
                        child: otherUserPhotoUrl == null
                            ? Text(
                                otherUserName[0].toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      if (hasUnread)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 20,
                              minHeight: 20,
                            ),
                            child: Text(
                              unreadCount > 9 ? '9+' : '$unreadCount',
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                  title: Text(
                    otherUserName,
                    style: TextStyle(
                      fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  subtitle: conversation.lastMessageContent != null
                      ? Text(
                          conversation.lastMessageSenderId == currentUser.uid
                              ? 'Vous: ${conversation.lastMessageContent}'
                              : conversation.lastMessageContent!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
                          ),
                        )
                      : null,
                  trailing: conversation.lastMessageTime != null
                      ? Text(
                          timeago.format(conversation.lastMessageTime!, locale: 'fr'),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal,
                          ),
                        )
                      : null,
                  onTap: () {
                    context.push(AppRoutes.chatViewPath(conversation.id));
                    
                    // Mark messages as read
                    if (hasUnread) {
                      ref.read(chatControllerProvider.notifier).markMessagesAsRead(
                        conversation.id,
                        currentUser.uid,
                      );
                    }
                  },
                );
              },
            ),
          );
        },
        loading: () => const LoadingWidget(message: 'Chargement des conversations...'),
        error: (error, stack) => ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(userConversationsProvider(currentUser.uid)),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Implement new conversation
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Nouvelle conversation à venir')),
          );
        },
        child: const Icon(Icons.edit),
      ),
    );
  }
}