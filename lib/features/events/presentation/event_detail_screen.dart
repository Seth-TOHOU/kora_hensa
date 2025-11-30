import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../core/widgets/custom_button.dart';
import '../controllers/event_controller.dart';

class EventDetailScreen extends ConsumerWidget {
  final String eventId;

  const EventDetailScreen({super.key, required this.eventId});

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'conference':
        return AppColors.info;
      case 'workshop':
        return AppColors.warning;
      case 'social':
        return AppColors.levelL3;
      case 'sports':
        return AppColors.success;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventAsync = ref.watch(eventProvider(eventId));
    final currentUser = ref.watch(currentUserProvider);

    return eventAsync.when(
      data: (event) {
        if (event == null) {
          return const Scaffold(
            body: ErrorDisplayWidget(
              message: 'Événement introuvable',
            ),
          );
        }

        final isOrganizer = currentUser?.uid == event.organizerId;
        final isParticipating = currentUser != null && event.isParticipating(currentUser.uid);
        final isInterested = currentUser != null && event.isInterested(currentUser.uid);
        final categoryColor = _getCategoryColor(event.category);
        final isPast = event.isPast();

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // App Bar with image
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                leading: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_back, color: AppColors.white),
                  ),
                  onPressed: () => context.pop(),
                ),
                actions: [
                  if (isOrganizer)
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.edit, color: AppColors.white),
                      ),
                      onPressed: () {
                        // TODO: Edit event
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Édition à venir')),
                        );
                      },
                    ),
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.share, color: AppColors.white),
                    ),
                    onPressed: () {
                      // TODO: Share event
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Partage à venir')),
                      );
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: event.imageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: event.imageUrl!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: AppColors.greyLight,
                            child: const Center(child: CircularProgressIndicator()),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: AppColors.greyLight,
                            child: const Icon(Icons.error),
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [categoryColor.withOpacity(0.7), categoryColor],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                        ),
                ),
              ),

              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category badge
                      Chip(
                        label: Text(
                          event.category.toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        backgroundColor: categoryColor,
                      ),
                      const SizedBox(height: 16),

                      // Title
                      Text(
                        event.title,
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Date and time
                      _InfoRow(
                        icon: Icons.calendar_today,
                        label: 'Date',
                        value: DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(event.startDate),
                      ),
                      const SizedBox(height: 12),
                      _InfoRow(
                        icon: Icons.access_time,
                        label: 'Horaire',
                        value: '${DateFormat('HH:mm').format(event.startDate)} - ${DateFormat('HH:mm').format(event.endDate)}',
                      ),
                      const SizedBox(height: 12),

                      // Location
                      _InfoRow(
                        icon: Icons.location_on,
                        label: 'Lieu',
                        value: event.location,
                      ),
                      const SizedBox(height: 12),

                      // Organizer
                      _InfoRow(
                        icon: Icons.person,
                        label: 'Organisateur',
                        value: event.organizerName,
                      ),
                      const SizedBox(height: 24),

                      // Stats
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              icon: Icons.people,
                              label: 'Participants',
                              value: '${event.participantsIds.length}/${event.maxParticipants}',
                              color: categoryColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.star,
                              label: 'Intéressés',
                              value: '${event.interestedIds.length}',
                              color: AppColors.warning,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Description
                      Text(
                        'Description',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        event.description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 100), // Space for bottom buttons
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Bottom action buttons
          bottomNavigationBar: !isPast && currentUser != null
              ? Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: isOrganizer
                        ? CustomButton(
                            text: 'Gérer l\'événement',
                            icon: Icons.settings,
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Gestion à venir')),
                              );
                            },
                          )
                        : Row(
                            children: [
                              IconButton(
                                onPressed: () async {
                                  if (isInterested) {
                                    await ref.read(eventControllerProvider.notifier).unmarkInterested(
                                      eventId,
                                      currentUser.uid,
                                    );
                                  } else {
                                    await ref.read(eventControllerProvider.notifier).markInterested(
                                      eventId,
                                      currentUser.uid,
                                    );
                                  }
                                },
                                icon: Icon(
                                  isInterested ? Icons.star : Icons.star_border,
                                  color: isInterested ? AppColors.warning : null,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: CustomButton(
                                  text: isParticipating ? 'Annuler' : event.isFull() ? 'Complet' : 'Participer',
                                  icon: isParticipating ? Icons.close : Icons.check,
                                  backgroundColor: isParticipating ? AppColors.error : null,
                                  onPressed: event.isFull() && !isParticipating
                                      ? null
                                      : () async {
                                          if (isParticipating) {
                                            await ref.read(eventControllerProvider.notifier).cancelParticipation(
                                              eventId,
                                              currentUser.uid,
                                            );
                                          } else {
                                            await ref.read(eventControllerProvider.notifier).participateEvent(
                                              eventId,
                                              currentUser.uid,
                                            );
                                          }
                                        },
                                ),
                              ),
                            ],
                          ),
                  ),
                )
              : null,
        );
      },
      loading: () => const Scaffold(
        body: LoadingWidget(message: 'Chargement...'),
      ),
      error: (error, stack) => Scaffold(
        body: ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(eventProvider(eventId)),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}