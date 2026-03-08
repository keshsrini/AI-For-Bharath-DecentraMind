import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import '../../../../core/constants/enums.dart';

part 'user_entity.g.dart';

@HiveType(typeId: 0)
class UserEntity extends Equatable {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String phone;
  
  @HiveField(2)
  final String name;
  
  @HiveField(3)
  final String role;
  
  @HiveField(4)
  final String? village;
  
  @HiveField(5)
  final String? panchayatId;
  
  @HiveField(6)
  final String language;
  
  @HiveField(7)
  final int points;
  
  @HiveField(8)
  final List<String> badges;
  
  @HiveField(9)
  final DateTime createdAt;
  
  const UserEntity({
    required this.id,
    required this.phone,
    required this.name,
    required this.role,
    this.village,
    this.panchayatId,
    required this.language,
    this.points = 0,
    this.badges = const [],
    required this.createdAt,
  });
  
  UserRole get userRole {
    switch (role) {
      case 'volunteer':
        return UserRole.volunteer;
      case 'officer':
        return UserRole.officer;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.citizen;
    }
  }
  
  UserEntity copyWith({
    String? id,
    String? phone,
    String? name,
    String? role,
    String? village,
    String? panchayatId,
    String? language,
    int? points,
    List<String>? badges,
    DateTime? createdAt,
  }) {
    return UserEntity(
      id: id ?? this.id,
      phone: phone ?? this.phone,
      name: name ?? this.name,
      role: role ?? this.role,
      village: village ?? this.village,
      panchayatId: panchayatId ?? this.panchayatId,
      language: language ?? this.language,
      points: points ?? this.points,
      badges: badges ?? this.badges,
      createdAt: createdAt ?? this.createdAt,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'name': name,
      'role': role,
      'village': village,
      'panchayat_id': panchayatId,
      'language': language,
      'points': points,
      'badges': badges,
      'created_at': createdAt.toIso8601String(),
    };
  }
  
  factory UserEntity.fromJson(Map<String, dynamic> json) {
    return UserEntity(
      id: json['id'] as String,
      phone: json['phone'] as String,
      name: json['name'] as String,
      role: json['role'] as String,
      village: json['village'] as String?,
      panchayatId: json['panchayat_id'] as String?,
      language: json['language'] as String? ?? 'ta',
      points: json['points'] as int? ?? 0,
      badges: (json['badges'] as List<dynamic>?)?.cast<String>() ?? [],
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
  
  @override
  List<Object?> get props => [
        id,
        phone,
        name,
        role,
        village,
        panchayatId,
        language,
        points,
        badges,
        createdAt,
      ];
}
