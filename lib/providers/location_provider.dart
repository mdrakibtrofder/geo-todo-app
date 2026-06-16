import 'package:flutter/foundation.dart';

import '../models/geo_location.dart';
import '../services/location_service.dart';

class LocationProvider extends ChangeNotifier {
  GeoLocation? _current;
  List<GeoLocation> _searchResults = [];
  bool _loading = false;
  String? _lastError;

  GeoLocation? get current => _current;
  List<GeoLocation> get searchResults => _searchResults;
  bool get loading => _loading;

  Future<void> load() async {
    await refreshCurrentLocation();
  }

  Future<void> refreshCurrentLocation() async {
    _loading = true;
    notifyListeners();
    final raw = await LocationService.instance.getCurrentGeoLocation();
    if (raw != null) {
      _current = await LocationService.instance.enrichWithAddress(raw);
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    _loading = true;
    notifyListeners();
    _searchResults = await LocationService.instance.searchPlace(query);
    _loading = false;
    notifyListeners();
  }

  double distanceBetween(GeoLocation a, GeoLocation b) {
    return LocationService.instance.distanceBetween(a, b);
  }

  void clearCurrent() {
    _current = null;
    notifyListeners();
  }

  void setManual(GeoLocation loc) {
    _current = loc;
    _lastError = null;
    notifyListeners();
  }
}
