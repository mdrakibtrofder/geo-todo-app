// Hand-written Hive TypeAdapter for ActivityCategory enum (typeId 4).
part of 'activity_category.dart';

class ActivityCategoryAdapter extends TypeAdapter<ActivityCategory> {
  @override
  final int typeId = 4;

  @override
  ActivityCategory read(BinaryReader reader) {
    final index = reader.readByte();
    if (index < 0 || index >= ActivityCategory.values.length) {
      return ActivityCategory.task;
    }
    return ActivityCategory.values[index];
  }

  @override
  void write(BinaryWriter writer, ActivityCategory obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActivityCategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
