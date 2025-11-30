import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class SalonModel extends Equatable {
  final String id;
  final String name;
  final String description;
  final String universityLevel; // L1, L2, L3
  final String? imageUrl;
  final List<String> memberIds;
  final List<String> adminIds;
  final String? lastMessageContent;
  final DateTime? lastMessageTime;
  final String? lastMessageSenderId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SalonModel({
    required this.id,
    required this.name,
    required this.description,
    required this.universityLevel,
    this.imageUrl,
    this.memberIds = const [],
    this.adminIds = const [],
    this.lastMessageContent,
    this.lastMessageTime,
    this.lastMessageSenderId,
    required this.createdAt,
    required this.updatedAt,
  });

  SalonModel copyWith({
    String? id,
    String? name,
    String? description,
    String? universityLevel,
    String? imageUrl,
    List<String>? memberIds,
    List<String>? adminIds,
    String? lastMessageContent,
    DateTime? lastMessageTime,
    String? lastMessageSenderId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SalonModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      universityLevel: universityLevel ?? this.universityLevel,
      imageUrl: imageUrl ?? this.imageUrl,
      memberIds: memberIds ?? this.memberIds,
      adminIds: adminIds ?? this.adminIds,
      lastMessageContent: lastMessageContent ?? this.lastMessageContent,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      lastMessageSenderId: lastMessageSenderId ?? this.lastMessageSenderId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'universityLevel': universityLevel,
      'imageUrl': imageUrl,
      'memberIds': memberIds,
      'adminIds': adminIds,
      'lastMessageContent': lastMessageContent,
      'lastMessageTime': lastMessageTime != null 
          ? Timestamp.fromDate(lastMessageTime!) 
          : null,
      'lastMessageSenderId': lastMessageSenderId,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory SalonModel.fromMap(Map<String, dynamic> map) {
    return SalonModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      universityLevel: map['universityLevel'] ?? 'L1',
      imageUrl: map['imageUrl'],
      memberIds: List<String>.from(map['memberIds'] ?? []),
      adminIds: List<String>.from(map['adminIds'] ?? []),
      lastMessageContent: map['lastMessageContent'],
      lastMessageTime: map['lastMessageTime'] != null
          ? (map['lastMessageTime'] as Timestamp).toDate()
          : null,
      lastMessageSenderId: map['lastMessageSenderId'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  bool isMember(String userId) => memberIds.contains(userId);
  bool isAdmin(String userId) => adminIds.contains(userId);

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        universityLevel,
        imageUrl,
        memberIds,
        adminIds,
        lastMessageContent,
        lastMessageTime,
        lastMessageSenderId,
        createdAt,
        updatedAt,
      ];
}