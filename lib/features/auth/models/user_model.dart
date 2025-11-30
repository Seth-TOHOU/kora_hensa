import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
  final String? bio;
  final String universityLevel; // L1, L2, L3
  final String role; // student, admin, moderator
  final bool isDarkMode;
  final List<String> followersIds;
  final List<String> followingIds;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? fcmToken;

  const UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.bio,
    required this.universityLevel,
    this.role = 'student',
    this.isDarkMode = false,
    this.followersIds = const [],
    this.followingIds = const [],
    required this.createdAt,
    required this.updatedAt,
    this.fcmToken,
  });

  UserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    String? bio,
    String? universityLevel,
    String? role,
    bool? isDarkMode,
    List<String>? followersIds,
    List<String>? followingIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? fcmToken,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      bio: bio ?? this.bio,
      universityLevel: universityLevel ?? this.universityLevel,
      role: role ?? this.role,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      followersIds: followersIds ?? this.followersIds,
      followingIds: followingIds ?? this.followingIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'bio': bio,
      'universityLevel': universityLevel,
      'role': role,
      'isDarkMode': isDarkMode,
      'followersIds': followersIds,
      'followingIds': followingIds,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'fcmToken': fcmToken,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      photoUrl: map['photoUrl'],
      bio: map['bio'],
      universityLevel: map['universityLevel'] ?? 'L1',
      role: map['role'] ?? 'student',
      isDarkMode: map['isDarkMode'] ?? false,
      followersIds: List<String>.from(map['followersIds'] ?? []),
      followingIds: List<String>.from(map['followingIds'] ?? []),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
      fcmToken: map['fcmToken'],
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        displayName,
        photoUrl,
        bio,
        universityLevel,
        role,
        isDarkMode,
        followersIds,
        followingIds,
        createdAt,
        updatedAt,
        fcmToken,
      ];
}