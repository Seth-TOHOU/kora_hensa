import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

enum ConversationType { direct, salon }

class ConversationModel extends Equatable {
  final String id;
  final ConversationType type;
  final List<String> participantIds;
  final Map<String, dynamic> participantDetails; // {userId: {name, photoUrl}}
  final String? lastMessageContent;
  final DateTime? lastMessageTime;
  final String? lastMessageSenderId;
  final Map<String, int> unreadCounts; // {userId: count}
  final DateTime createdAt;
  final DateTime updatedAt;

  const ConversationModel({
    required this.id,
    required this.type,
    required this.participantIds,
    this.participantDetails = const {},
    this.lastMessageContent,
    this.lastMessageTime,
    this.lastMessageSenderId,
    this.unreadCounts = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  ConversationModel copyWith({
    String? id,
    ConversationType? type,
    List<String>? participantIds,
    Map<String, dynamic>? participantDetails,
    String? lastMessageContent,
    DateTime? lastMessageTime,
    String? lastMessageSenderId,
    Map<String, int>? unreadCounts,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ConversationModel(
      id: id ?? this.id,
      type: type ?? this.type,
      participantIds: participantIds ?? this.participantIds,
      participantDetails: participantDetails ?? this.participantDetails,
      lastMessageContent: lastMessageContent ?? this.lastMessageContent,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      lastMessageSenderId: lastMessageSenderId ?? this.lastMessageSenderId,
      unreadCounts: unreadCounts ?? this.unreadCounts,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.name,
      'participantIds': participantIds,
      'participantDetails': participantDetails,
      'lastMessageContent': lastMessageContent,
      'lastMessageTime': lastMessageTime != null
          ? Timestamp.fromDate(lastMessageTime!)
          : null,
      'lastMessageSenderId': lastMessageSenderId,
      'unreadCounts': unreadCounts,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory ConversationModel.fromMap(Map<String, dynamic> map) {
    return ConversationModel(
      id: map['id'] ?? '',
      type: ConversationType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => ConversationType.direct,
      ),
      participantIds: List<String>.from(map['participantIds'] ?? []),
      participantDetails: Map<String, dynamic>.from(map['participantDetails'] ?? {}),
      lastMessageContent: map['lastMessageContent'],
      lastMessageTime: map['lastMessageTime'] != null
          ? (map['lastMessageTime'] as Timestamp).toDate()
          : null,
      lastMessageSenderId: map['lastMessageSenderId'],
      unreadCounts: Map<String, int>.from(map['unreadCounts'] ?? {}),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  int getUnreadCount(String userId) => unreadCounts[userId] ?? 0;
  
  String getOtherParticipantName(String currentUserId) {
    final otherParticipantId = participantIds.firstWhere(
      (id) => id != currentUserId,
      orElse: () => '',
    );
    return participantDetails[otherParticipantId]?['name'] ?? 'Unknown';
  }
  
  String? getOtherParticipantPhotoUrl(String currentUserId) {
    final otherParticipantId = participantIds.firstWhere(
      (id) => id != currentUserId,
      orElse: () => '',
    );
    return participantDetails[otherParticipantId]?['photoUrl'];
  }

  @override
  List<Object?> get props => [
        id,
        type,
        participantIds,
        participantDetails,
        lastMessageContent,
        lastMessageTime,
        lastMessageSenderId,
        unreadCounts,
        createdAt,
        updatedAt,
      ];
}