import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/providers/providers.dart';
import '../../../../core/controllers/theme_controller.dart';
import '../../auth/controllers/auth_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeController = ref.watch(themeControllerProvider.notifier);
    final currentTheme = ref.watch(themeControllerProvider);
    final isDark = currentTheme == ThemeMode.dark;
    final currentUserProfile = ref.watch(currentUserProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
      ),
      body: ListView(
        children: [
          // Profile section
          ListTile(
            leading: CircleAvatar(
              backgroundImage: currentUserProfile.value?.photoUrl != null
                  ? NetworkImage(currentUserProfile.value!.photoUrl!)
                  : null,
              child: currentUserProfile.value?.photoUrl == null
                  ? const Icon(Icons.person)
                  : null,
            ),
            title: Text(currentUserProfile.value?.displayName ?? 'Utilisateur'),
            subtitle: Text(currentUserProfile.value?.email ?? ''),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              final currentUser = ref.read(currentUserProvider);
              if (currentUser != null) {
                context.push(AppRoutes.profilePath(currentUser.uid));
              }
            },
          ),
          const Divider(),

          // Appearance section
          _SectionHeader(title: 'Apparence'),
          SwitchListTile(
            secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
            title: const Text('Mode sombre'),
            subtitle: Text(isDark ? 'Activé' : 'Désactivé'),
            value: isDark,
            onChanged: (value) async {
              await themeController.toggleTheme();
            },
            activeColor: AppColors.primary,
          ),

          const Divider(),

          // Account section
          _SectionHeader(title: 'Compte'),
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('Modifier le profil'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.editProfile),
          ),
          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text('Confidentialité et sécurité'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fonctionnalité à venir')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Notifications'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fonctionnalité à venir')),
              );
            },
          ),

          const Divider(),

          // Admin section (only for admins)
          if (currentUserProfile.value?.role == 'admin') ...[
            _SectionHeader(title: 'Administration'),
            ListTile(
              leading: const Icon(Icons.admin_panel_settings, color: AppColors.warning),
              title: const Text('Panneau d\'administration'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.admin),
            ),
            const Divider(),
          ],

          // Support section
          _SectionHeader(title: 'Support'),
          ListTile(
            leading: const Icon(Icons.help),
            title: const Text('Aide et support'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fonctionnalité à venir')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('À propos'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Kora',
                applicationVersion: '1.0.0',
                applicationIcon: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.school,
                    size: 30,
                    color: AppColors.white,
                  ),
                ),
                children: [
                  const Text('Réseau social universitaire'),
                  const SizedBox(height: 8),
                  const Text('Connectez-vous avec votre communauté étudiante'),
                ],
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.description),
            title: const Text('Conditions d\'utilisation'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fonctionnalité à venir')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip),
            title: const Text('Politique de confidentialité'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fonctionnalité à venir')),
              );
            },
          ),

          const Divider(),

          // Logout section
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: const Text(
              'Se déconnecter',
              style: TextStyle(color: AppColors.error),
            ),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Déconnexion'),
                  content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Annuler'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text(
                        'Se déconnecter',
                        style: TextStyle(color: AppColors.error),
                      ),
                    ),
                  ],
                ),
              );

              if (confirm == true && context.mounted) {
                await ref.read(authControllerProvider.notifier).signOut();
                if (context.mounted) {
                  context.go(AppRoutes.login);
                }
              }
            },
          ),

          // Delete account
          ListTile(
            leading: const Icon(Icons.delete_forever, color: AppColors.error),
            title: const Text(
              'Supprimer mon compte',
              style: TextStyle(color: AppColors.error),
            ),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Supprimer le compte'),
                  content: const Text(
                    'Cette action est irréversible. Toutes vos données seront définitivement supprimées.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Annuler'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text(
                        'Supprimer',
                        style: TextStyle(color: AppColors.error),
                      ),
                    ),
                  ],
                ),
              );

              if (confirm == true && context.mounted) {
                final currentUser = ref.read(currentUserProvider);
                if (currentUser != null) {
                  await ref.read(authControllerProvider.notifier).deleteAccount(currentUser.uid);
                  if (context.mounted) {
                    context.go(AppRoutes.login);
                  }
                }
              }
            },
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}