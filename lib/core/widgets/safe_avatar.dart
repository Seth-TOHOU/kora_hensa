import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_colors.dart';

/// Widget d'avatar sécurisé qui gère les cas où le nom est vide
class SafeAvatar extends StatelessWidget {
  final String? photoUrl;
  final String name;
  final double radius;

  const SafeAvatar({
    super.key,
    this.photoUrl,
    required this.name,
    this.radius = 20,
  });

  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    
    final words = trimmed.split(' ');
    if (words.length >= 2) {
      // Prendre la première lettre des deux premiers mots
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    } else {
      // Prendre la première lettre
      return trimmed[0].toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundImage: photoUrl != null && photoUrl!.isNotEmpty
          ? CachedNetworkImageProvider(photoUrl!)
          : null,
      child: photoUrl == null || photoUrl!.isEmpty
          ? Text(
              _getInitials(name),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.white,
                fontSize: radius * 0.5,
              ),
            )
          : null,
    );
  }
}