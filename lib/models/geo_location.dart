import 'package:hive/hive.dart';

part 'geo_location.g.dart';

@HiveType(typeId: 1)
class GeoLocation {
  GeoLocation({
    required this.latitude,
    required this.longitude,
    this.address,
    this.city,
    this.country,
    this.postalCode,
    this.placeName,
    DateTime? capturedAt,
  }) : capturedAt = capturedAt ?? DateTime.now();

  @HiveField(0)
  double latitude;

  @HiveField(1)
  double longitude;

  @HiveField(2)
  String? address;

  @HiveField(3)
  String? city;

  @HiveField(4)
  String? country;

  @HiveField(5)
  String? postalCode;

  @HiveField(6)
  String? placeName;

  @HiveField(7)
  DateTime capturedAt;

  String get displayLabel {
    if (placeName != null && placeName!.isNotEmpty) return placeName!;
    if (address != null && address!.isNotEmpty) return address!;
    if (city != null && country != null) return '$city, $country';
    return '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
  }

  String get shortLabel {
    if (placeName != null && placeName!.isNotEmpty) return placeName!;
    if (city != null && city!.isNotEmpty) return city!;
    return '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
  }

  GeoLocation copyWith({
    double? latitude,
    double? longitude,
    String? address,
    String? city,
    String? country,
    String? postalCode,
    String? placeName,
    DateTime? capturedAt,
  }) {
    return GeoLocation(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      postalCode: postalCode ?? this.postalCode,
      placeName: placeName ?? this.placeName,
      capturedAt: capturedAt ?? this.capturedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
        'city': city,
        'country': country,
        'postalCode': postalCode,
        'placeName': placeName,
        'capturedAt': capturedAt.toIso8601String(),
      };

  factory GeoLocation.fromJson(Map<String, dynamic> json) => GeoLocation(
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        address: json['address'] as String?,
        city: json['city'] as String?,
        country: json['country'] as String?,
        postalCode: json['postalCode'] as String?,
        placeName: json['placeName'] as String?,
        capturedAt: json['capturedAt'] != null
            ? DateTime.parse(json['capturedAt'] as String)
            : null,
      );
}
