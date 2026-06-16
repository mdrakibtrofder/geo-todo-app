import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../models/geo_location.dart';

class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();

  Future<bool> ensurePermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  Future<GeoLocation?> getCurrentGeoLocation() async {
    final ok = await ensurePermission();
    if (!ok) return null;
    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      return GeoLocation(
        latitude: pos.latitude,
        longitude: pos.longitude,
      );
    } catch (_) {
      return null;
    }
  }

  Future<GeoLocation> enrichWithAddress(GeoLocation loc) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        loc.latitude,
        loc.longitude,
      );
      if (placemarks.isEmpty) return loc;
      final p = placemarks.first;
      final parts = <String>[
        if ((p.name ?? '').isNotEmpty) p.name!,
        if ((p.subLocality ?? '').isNotEmpty) p.subLocality!,
        if ((p.locality ?? '').isNotEmpty) p.locality!,
        if ((p.administrativeArea ?? '').isNotEmpty) p.administrativeArea!,
        if ((p.country ?? '').isNotEmpty) p.country!,
      ];
      final address = parts.join(', ');
      return loc.copyWith(
        address: address.isEmpty ? null : address,
        city: (p.locality ?? '').isEmpty ? null : p.locality,
        country: (p.country ?? '').isEmpty ? null : p.country,
        postalCode: (p.postalCode ?? '').isEmpty ? null : p.postalCode,
        placeName: (p.name ?? '').isEmpty ? loc.placeName : p.name,
      );
    } catch (_) {
      return loc;
    }
  }

  Future<List<GeoLocation>> searchPlace(String query) async {
    if (query.trim().isEmpty) return [];
    try {
      final locations = await locationFromAddress(query);
      return locations.map((l) {
        return GeoLocation(
          latitude: l.latitude,
          longitude: l.longitude,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  double distanceBetween(GeoLocation a, GeoLocation b) {
    return Geolocator.distanceBetween(
          a.latitude,
          a.longitude,
          b.latitude,
          b.longitude,
        ) /
        1000.0;
  }
}
