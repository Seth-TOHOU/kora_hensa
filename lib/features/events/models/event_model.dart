import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class EventModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final String location;
  final DateTime startDate;
  final DateTime endDate;
  final String organizerId;
  final String organizerName;
  final List<String> participantsIds;
  final List<String> interestedIds;
  final String category; // conference, workshop, social, sports, etc.
  final int maxParticipants;
  final bool isPublic;
  final DateTime createdAt;
  final DateTime updatedAt;

  const EventModel({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.location,
    required this.startDate,
    required this.endDate,
    required this.organizerId,
    required this.organizerName,
    this.participantsIds = const [],
    this.interestedIds = const [],
    required this.category,
    this.maxParticipants = 100,
    this.isPublic = true,
    required this.createdAt,
    required this.updatedAt,
  });

  EventModel copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    String? location,
    DateTime? startDate,
    DateTime? endDate,
    String? organizerId,
    String? organizerName,
    List<String>? participantsIds,
    List<String>? interestedIds,
    String? category,
    int? maxParticipants,
    bool? isPublic,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      location: location ?? this.location,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      organizerId: organizerId ?? this.organizerId,
      organizerName: organizerName ?? this.organizerName,
      participantsIds: participantsIds ?? this.participantsIds,
      interestedIds: interestedIds ?? this.interestedIds,
      category: category ?? this.category,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      isPublic: isPublic ?? this.isPublic,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'location': location,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'organizerId': organizerId,
      'organizerName': organizerName,
      'participantsIds': participantsIds,
      'interestedIds': interestedIds,
      'category': category,
      'maxParticipants': maxParticipants,
      'isPublic': isPublic,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'],
      location: map['location'] ?? '',
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      organizerId: map['organizerId'] ?? '',
      organizerName: map['organizerName'] ?? '',
      participantsIds: List<String>.from(map['participantsIds'] ?? []),
      interestedIds: List<String>.from(map['interestedIds'] ?? []),
      category: map['category'] ?? '',
      maxParticipants: map['maxParticipants'] ?? 100,
      isPublic: map['isPublic'] ?? true,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  bool isParticipating(String userId) => participantsIds.contains(userId);
  bool isInterested(String userId) => interestedIds.contains(userId);
  bool isFull() => participantsIds.length >= maxParticipants;
  bool isPast() => endDate.isBefore(DateTime.now());
  bool isUpcoming() => startDate.isAfter(DateTime.now());
  bool isOngoing() => DateTime.now().isAfter(startDate) && DateTime.now().isBefore(endDate);

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        imageUrl,
        location,
        startDate,
        endDate,
        organizerId,
        organizerName,
        participantsIds,
        interestedIds,
        category,
        maxParticipants,
        isPublic,
        createdAt,
        updatedAt,
      ];
}