import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../core/theme/app_colors.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/providers/providers.dart';
import '../models/salon_model.dart';
import '../../chat/controllers/chat_controller.dart';

class SalonCard extends ConsumerWidget {
  final SalonModel salon;

  const SalonCard({super.key, required this.salon});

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final isMember = currentUser != null && salon.isMember(currentUser.uid);
    final isAdmin = currentUser != null && salon.isAdmin(currentUser.uid);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    timeago.setLocaleMessages('fr', timeago.FrMessages());

    return Card(
      child: InkWell(
        onTap: isMember
            ? () => context.push(AppRoutes.salonChatPath(salon.id))
            : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  // Level badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getLevelColor(salon.universityLevel).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.school,
                          size: 16,
                          color: _getLevelColor(salon.universityLevel),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          salon.universityLevel,
                          style: TextStyle(
                            color: _getLevelColor(salon.universityLevel),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  // Member count
                  Row(
                    children: [
                      Icon(
                        Icons.people,
                        size: 16,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${salon.memberIds.length}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Name
              Row(
                children: [
                  Expanded(
                    child: Text(
                      salon.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (isAdmin)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'Admin',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Description
              Text(
                salon.description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              // Last message
              if (salon.lastMessageContent != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark 
                        ? AppColors.backgroundDark.withOpacity(0.5)
                        : AppColors.backgroundLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 14,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          salon.lastMessageContent!,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (salon.lastMessageTime != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          timeago.format(salon.lastMessageTime!, locale: 'fr'),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              
              const SizedBox(height: 12),

              // Action button
              SizedBox(
                width: double.infinity,
                child: isMember
                    ? ElevatedButton.icon(
                        onPressed: () => context.push(AppRoutes.salonChatPath(salon.id)),
                        icon: const Icon(Icons.chat, size: 20),
                        label: const Text('Ouvrir'),
                      )
                    : OutlinedButton.icon(
                        onPressed: currentUser != null
                            ? () async {
                                await ref.read(chatControllerProvider.notifier).joinSalon(
                                  salon.id,
                                  currentUser.uid,
                                );
                                
                                if (context.mounted) {
                                  final state = ref.read(chatControllerProvider);
                                  if (state.successMessage != null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(state.successMessage!),
                                        backgroundColor: AppColors.success,
                                      ),
                                    );
                                  }
                                }
                              }
                            : null,
                        icon: const Icon(Icons.add, size: 20),
                        label: const Text('Rejoindre'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}