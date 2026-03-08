// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'complaint_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ComplaintEntityAdapter extends TypeAdapter<ComplaintEntity> {
  @override
  final int typeId = 1;

  @override
  ComplaintEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ComplaintEntity(
      id: fields[0] as String,
      citizenId: fields[1] as String,
      category: fields[2] as String,
      description: fields[3] as String,
      photos: (fields[4] as List).cast<String>(),
      audioUrl: fields[5] as String?,
      lat: fields[6] as double,
      lng: fields[7] as double,
      village: fields[8] as String,
      panchayatId: fields[9] as String,
      language: fields[10] as String,
      translatedDescription: fields[11] as String?,
      status: fields[12] as String,
      priority: fields[13] as String,
      assignedOfficerId: fields[14] as String?,
      volunteerId: fields[15] as String?,
      slaDeadline: fields[16] as DateTime,
      createdAt: fields[17] as DateTime,
      updatedAt: fields[18] as DateTime,
      resolvedAt: fields[19] as DateTime?,
      upvoteCount: fields[20] as int,
      citizenConfirmed: fields[21] as bool?,
      satisfactionRating: fields[22] as int?,
      resolutionNote: fields[23] as String?,
      resolutionPhotos: (fields[24] as List?)?.cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, ComplaintEntity obj) {
    writer
      ..writeByte(25)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.citizenId)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.photos)
      ..writeByte(5)
      ..write(obj.audioUrl)
      ..writeByte(6)
      ..write(obj.lat)
      ..writeByte(7)
      ..write(obj.lng)
      ..writeByte(8)
      ..write(obj.village)
      ..writeByte(9)
      ..write(obj.panchayatId)
      ..writeByte(10)
      ..write(obj.language)
      ..writeByte(11)
      ..write(obj.translatedDescription)
      ..writeByte(12)
      ..write(obj.status)
      ..writeByte(13)
      ..write(obj.priority)
      ..writeByte(14)
      ..write(obj.assignedOfficerId)
      ..writeByte(15)
      ..write(obj.volunteerId)
      ..writeByte(16)
      ..write(obj.slaDeadline)
      ..writeByte(17)
      ..write(obj.createdAt)
      ..writeByte(18)
      ..write(obj.updatedAt)
      ..writeByte(19)
      ..write(obj.resolvedAt)
      ..writeByte(20)
      ..write(obj.upvoteCount)
      ..writeByte(21)
      ..write(obj.citizenConfirmed)
      ..writeByte(22)
      ..write(obj.satisfactionRating)
      ..writeByte(23)
      ..write(obj.resolutionNote)
      ..writeByte(24)
      ..write(obj.resolutionPhotos);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ComplaintEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
