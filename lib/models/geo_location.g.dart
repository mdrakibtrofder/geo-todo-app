// Hand-written Hive TypeAdapter for GeoLocation (typeId 1).
part of 'geo_location.dart';

class GeoLocationAdapter extends TypeAdapter<GeoLocation> {
  @override
  final int typeId = 1;

  @override
  GeoLocation read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GeoLocation(
      latitude: fields[0] as double,
      longitude: fields[1] as double,
      address: fields[2] as String?,
      city: fields[3] as String?,
      country: fields[4] as String?,
      postalCode: fields[5] as String?,
      placeName: fields[6] as String?,
      capturedAt: fields[7] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, GeoLocation obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.latitude)
      ..writeByte(1)
      ..write(obj.longitude)
      ..writeByte(2)
      ..write(obj.address)
      ..writeByte(3)
      ..write(obj.city)
      ..writeByte(4)
      ..write(obj.country)
      ..writeByte(5)
      ..write(obj.postalCode)
      ..writeByte(6)
      ..write(obj.placeName)
      ..writeByte(7)
      ..write(obj.capturedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GeoLocationAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
