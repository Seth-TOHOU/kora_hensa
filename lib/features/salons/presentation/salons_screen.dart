import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/error_widget.dart';
import '../../chat/controllers/chat_controller.dart';
import '../widgets/salon_card.dart';
import '../../auth/controllers/auth_controller.dart';


class SalonsScreen extends ConsumerStatefulWidget {
  const SalonsScreen({super.key});

  @override
  ConsumerState<SalonsScreen> createState() => _SalonsScreenState();
}

class _SalonsScreenState extends ConsumerState<SalonsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedLevel = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      setState(() {
        switch (_tabController.index) {
          case 0:
            _selectedLevel = 'all';
            break;
          case 1:
            _selectedLevel = 'L1';
            break;
          case 2:
            _selectedLevel = 'L2';
            break;
          case 3:
            _selectedLevel = 'L3';
            break;
        }
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _showCreateSalonDialog() async {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    String selectedLevel = 'L1';

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Créer un salon'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nom du salon',
                    hintText: 'Ex: Entraide L1',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'De quoi parle ce salon ?',
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedLevel,
                  decoration: const InputDecoration(
                    labelText: 'Niveau',
                  ),
                  items: AppConstants.universityLevels.map((level) {
                    return DropdownMenuItem(
                      value: level,
                      child: Text('Licence $level'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedLevel = value!;
                    });
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                if (nameController.text.trim().isNotEmpty &&
                    descriptionController.text.trim().isNotEmpty) {
                  Navigator.pop(context, {
                    'name': nameController.text.trim(),
                    'description': descriptionController.text.trim(),
                    'level': selectedLevel,
                  });
                }
              },
              child: const Text('Créer'),
            ),
          ],
        ),
      ),
    );

    if (result != null) {
      final currentUser = ref.read(currentUserProvider);
      if (currentUser == null) return;

      await ref.read(chatControllerProvider.notifier).createSalon(
        name: result['name'],
        description: result['description'],
        universityLevel: result['level'],
        creatorId: currentUser.uid,
      );

      if (mounted) {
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
  }

  @override
  Widget build(BuildContext context) {
    final currentUserProfile = ref.watch(currentUserProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Salons'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Tous'),
            Tab(text: 'L1'),
            Tab(text: 'L2'),
            Tab(text: 'L3'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSalonsList('all'),
          _buildSalonsList('L1'),
          _buildSalonsList('L2'),
          _buildSalonsList('L3'),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateSalonDialog,
        icon: const Icon(Icons.add),
        label: const Text('Créer un salon'),
      ),
    );
  }

  Widget _buildSalonsList(String level) {
    final salonsAsync = level == 'all'
        ? ref.watch(allSalonsProvider)
        : ref.watch(salonsByLevelProvider(level));

    return salonsAsync.when(
      data: (salons) {
        if (salons.isEmpty) {
          return EmptyStateWidget(
            message: 'Aucun salon',
            subtitle: level == 'all'
                ? 'Créez le premier salon !'
                : 'Aucun salon pour ce niveau',
            icon: Icons.groups_outlined,
            onAction: _showCreateSalonDialog,
            actionLabel: 'Créer un salon',
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            if (level == 'all') {
              ref.invalidate(allSalonsProvider);
            } else {
              ref.invalidate(salonsByLevelProvider(level));
            }
          },
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: salons.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return SalonCard(salon: salons[index]);
            },
          ),
        );
      },
      loading: () => const LoadingWidget(message: 'Chargement des salons...'),
      error: (error, stack) => ErrorDisplayWidget(
        message: error.toString(),
        onRetry: () {
          if (level == 'all') {
            ref.invalidate(allSalonsProvider);
          } else {
            ref.invalidate(salonsByLevelProvider(level));
          }
        },
      ),
    );
  }
}