import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import '../../../../core/constants/enums.dart';

part 'complaint_entity.g.dart';

@HiveType(typeId: 1)
class ComplaintEntity extends Equatable {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String citizenId;
  
  @HiveField(2)
  final String category;
  
  @HiveField(3)
  final String description;
  
  @HiveField(4)
  final List<String> photos;
  
  @HiveField(5)
  final String? audioUrl;
  
  @HiveField(6)
  final double lat;
  
  @HiveField(7)
  final double lng;
  
  @HiveField(8)
  final String village;
  
  @HiveField(9)
  final String panchayatId;
  
  @HiveField(10)
  final String language;
  
  @HiveField(11)
  final String? translatedDescription;
  
  @HiveField(12)
  final String status;
  
  @HiveField(13)
  final String priority;
  
  @HiveField(14)
  final String? assignedOfficerId;
  
  @HiveField(15)
  final String? volunteerId;
  
  @HiveField(16)
  final DateTime slaDeadline;
  
  @HiveField(17)
  final DateTime createdAt;
  
  @HiveField(18)
  final DateTime updatedAt;
  
  @HiveField(19)
  final DateTime? resolvedAt;
  
  @HiveField(20)
  final int upvoteCount;
  
  @HiveField(21)
  final bool? citizenConfirmed;
  
  @HiveField(22)
  final int? satisfactionRating;
  
  @HiveField(23)
  final String? resolutionNote;
  
  @HiveField(24)
  final List<String>? resolutionPhotos;
  
  const ComplaintEntity({
    required this.id,
    required this.citizenId,
    required this.category,
    required this.description,
    this.photos = const [],
    this.audioUrl,
    required this.lat,
    required this.lng,
    required this.village,
    required this.panchayatId,
    required this.language,
    this.translatedDescription,
    required this.status,
    required this.priority,
    this.assignedOfficerId,
    this.volunteerId,
    required this.slaDeadline,
    required this.createdAt,
    required this.updatedAt,
    this.resolvedAt,
    this.upvoteCount = 0,
    this.citizenConfirmed,
    this.satisfactionRating,
    this.resolutionNote,
    this.resolutionPhotos,
  });
  
  ComplaintStatus get complaintStatus {
    switch (status) {
      case 'verified':
        return ComplaintStatus.verified;
      case 'in_progress':
        return ComplaintStatus.inProgress;
      case 'resolved':
        return ComplaintStatus.resolved;
      case 'escalated':
        return ComplaintStatus.escalated;
      case 'disputed':
        return ComplaintStatus.disputed;
      case 'rejected':
        return ComplaintStatus.rejected;
      default:
        return ComplaintStatus.pending;
    }
  }
  
  ComplaintCategory get complaintCategory {
    switch (category) {
      case 'sanitation':
        return ComplaintCategory.sanitation;
      case 'health':
        return ComplaintCategory.health;
      case 'roads':
        return ComplaintCategory.roads;
      case 'electricity':
        return ComplaintCategory.electricity;
      case 'agriculture':
        return ComplaintCategory.agriculture;
      case 'other':
        return ComplaintCategory.other;
      default:
        return ComplaintCategory.water;
    }
  }
  
  double get slaProgress {
    final now = DateTime.now();
    final total = slaDeadline.difference(createdAt).inMilliseconds;
    final elapsed = now.difference(createdAt).inMilliseconds;
    return (elapsed / total).clamp(0.0, 1.0);
  }
  
  bool get isSlaBreached => DateTime.now().isAfter(slaDeadline);
  
  ComplaintEntity copyWith({
    String? id,
    String? citizenId,
    String? category,
    String? description,
    List<String>? photos,
    String? audioUrl,
    double? lat,
    double? lng,
    String? village,
    String? panchayatId,
    String? language,
    String? translatedDescription,
    String? status,
    String? priority,
    String? assignedOfficerId,
    String? volunteerId,
    DateTime? slaDeadline,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? resolvedAt,
    int? upvoteCount,
    bool? citizenConfirmed,
    int? satisfactionRating,
    String? resolutionNote,
    List<String>? resolutionPhotos,
  }) {
    return ComplaintEntity(
      id: id ?? this.id,
      citizenId: citizenId ?? this.citizenId,
      category: category ?? this.category,
      description: description ?? this.description,
      photos: photos ?? this.photos,
      audioUrl: audioUrl ?? this.audioUrl,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      village: village ?? this.village,
      panchayatId: panchayatId ?? this.panchayatId,
      language: language ?? this.language,
      translatedDescription: translatedDescription ?? this.translatedDescription,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      assignedOfficerId: assignedOfficerId ?? this.assignedOfficerId,
      volunteerId: volunteerId ?? this.volunteerId,
      slaDeadline: slaDeadline ?? this.slaDeadline,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      upvoteCount: upvoteCount ?? this.upvoteCount,
      citizenConfirmed: citizenConfirmed ?? this.citizenConfirmed,
      satisfactionRating: satisfactionRating ?? this.satisfactionRating,
      resolutionNote: resolutionNote ?? this.resolutionNote,
      resolutionPhotos: resolutionPhotos ?? this.resolutionPhotos,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'citizen_id': citizenId,
      'category': category,
      'description': description,
      'photos': photos,
      'audio_url': audioUrl,
      'lat': lat,
      'lng': lng,
      'village': village,
      'panchayat_id': panchayatId,
      'language': language,
      'translated_description': translatedDescription,
      'status': status,
      'priority': priority,
      'assigned_officer_id': assignedOfficerId,
      'volunteer_id': volunteerId,
      'sla_deadline': slaDeadline.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'resolved_at': resolvedAt?.toIso8601String(),
      'upvote_count': upvoteCount,
      'citizen_confirmed': citizenConfirmed,
      'satisfaction_rating': satisfactionRating,
      'resolution_note': resolutionNote,
      'resolution_photos': resolutionPhotos,
    };
  }
  
  factory ComplaintEntity.fromJson(Map<String, dynamic> json) {
    return ComplaintEntity(
      id: json['id'] as String,
      citizenId: json['citizen_id'] as String,
      category: json['category'] as String,
      description: json['description'] as String,
      photos: (json['photos'] as List<dynamic>?)?.cast<String>() ?? [],
      audioUrl: json['audio_url'] as String?,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      village: json['village'] as String,
      panchayatId: json['panchayat_id'] as String,
      language: json['language'] as String,
      translatedDescription: json['translated_description'] as String?,
      status: json['status'] as String,
      priority: json['priority'] as String? ?? 'medium',
      assignedOfficerId: json['assigned_officer_id'] as String?,
      volunteerId: json['volunteer_id'] as String?,
      slaDeadline: DateTime.parse(json['sla_deadline'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      resolvedAt: json['resolved_at'] != null 
          ? DateTime.parse(json['resolved_at'] as String) 
          : null,
      upvoteCount: json['upvote_count'] as int? ?? 0,
      citizenConfirmed: json['citizen_confirmed'] as bool?,
      satisfactionRating: json['satisfaction_rating'] as int?,
      resolutionNote: json['resolution_note'] as String?,
      resolutionPhotos: (json['resolution_photos'] as List<dynamic>?)?.cast<String>(),
    );
  }
  
  @override
  List<Object?> get props => [
        id,
        citizenId,
        category,
        description,
        photos,
        audioUrl,
        lat,
        lng,
        village,
        panchayatId,
        language,
        translatedDescription,
        status,
        priority,
        assignedOfficerId,
        volunteerId,
        slaDeadline,
        createdAt,
        updatedAt,
        resolvedAt,
        upvoteCount,
        citizenConfirmed,
        satisfactionRating,
        resolutionNote,
        resolutionPhotos,
      ];
}
