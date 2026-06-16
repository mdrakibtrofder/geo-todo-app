// Hand-written Hive TypeAdapter for Activity (typeId 0).
part of 'activity.dart';

class ActivityAdapter extends TypeAdapter<Activity> {
  @override
  final int typeId = 0;

  @override
  Activity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Activity(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String? ?? '',
      category: fields[3] as ActivityCategory,
      priority: fields[4] as int? ?? 1,
      status: fields[5] as String? ?? 'pending',
      createdAt: fields[6] as DateTime,
      dueDate: fields[7] as DateTime?,
      reminderAt: fields[8] as DateTime?,
      location: fields[9] as GeoLocation?,
      imagePaths: (fields[10] as List?)?.cast<String>(),
      generatedImageUrl: fields[11] as String?,
      notes: fields[12] as String? ?? '',
      tags: (fields[13] as List?)?.cast<String>(),
      isFavorite: fields[14] as bool? ?? false,
      completedAt: fields[15] as DateTime?,
      estimatedCost: fields[16] as double?,
      currency: fields[17] as String? ?? 'USD',
    )..updatedAt = fields[18] as DateTime?;
  }

  @override
  void write(BinaryWriter writer, Activity obj) {
    writer
      ..writeByte(19)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.priority)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.dueDate)
      ..writeByte(8)
      ..write(obj.reminderAt)
      ..writeByte(9)
      ..write(obj.location)
      ..writeByte(10)
      ..write(obj.imagePaths)
      ..writeByte(11)
      ..write(obj.generatedImageUrl)
      ..writeByte(12)
      ..write(obj.notes)
      ..writeByte(13)
      ..write(obj.tags)
      ..writeByte(14)
      ..write(obj.isFavorite)
      ..writeByte(15)
      ..write(obj.completedAt)
      ..writeByte(16)
      ..write(obj.estimatedCost)
      ..writeByte(17)
      ..write(obj.currency)
      ..writeByte(18)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActivityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
