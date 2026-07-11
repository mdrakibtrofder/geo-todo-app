import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/activity.dart';
import '../models/activity_category.dart';
import '../models/geo_location.dart';
import '../services/hive_service.dart';

class ActivityProvider extends ChangeNotifier {
  ActivityProvider() {
    _box = HiveService.instance.activitiesBox;
    _box.listenable().addListener(_onBoxChanged);
  }

  late final Box<Activity> _box;

  String _query = '';
  ActivityCategory? _filterCategory;
  bool _showCompleted = true;

  String get query => _query;
  ActivityCategory? get filterCategory => _filterCategory;
  bool get showCompleted => _showCompleted;

  void setQuery(String q) {
    _query = q;
    notifyListeners();
  }

  void setFilterCategory(ActivityCategory? cat) {
    _filterCategory = cat;
    notifyListeners();
  }

  void toggleShowCompleted() {
    _showCompleted = !_showCompleted;
    notifyListeners();
  }

  void _onBoxChanged() => notifyListeners();

  List<Activity> get all {
    final list = _box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  /// Convenience alias matching the name used by some screens.
  List<Activity> get activities => all;

  List<Activity> get visible {
    final list = all;
    return list.where((a) {
      if (!_showCompleted && a.isCompleted) return false;
      if (_filterCategory != null && a.category != _filterCategory) return false;
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return a.title.toLowerCase().contains(q) ||
          a.description.toLowerCase().contains(q) ||
          a.notes.toLowerCase().contains(q);
    }).toList();
  }

  Map<ActivityCategory, int> get categoryCounts {
    final m = <ActivityCategory, int>{};
    for (final a in _box.values) {
      m[a.category] = (m[a.category] ?? 0) + 1;
    }
    return m;
  }

  List<Activity> get geoTagged =>
      _box.values.where((a) => a.hasLocation).toList();

  List<Activity> get todays {
    final now = DateTime.now();
    return _box.values.where((a) {
      return a.createdAt.year == now.year &&
          a.createdAt.month == now.month &&
          a.createdAt.day == now.day;
    }).toList();
  }

  List<Activity> byCategory(ActivityCategory cat) {
    final list = _box.values.where((a) => a.category == cat).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Activity? getById(String id) {
    for (final a in _box.values) {
      if (a.id == id) return a;
    }
    return null;
  }

  /// Alias for `getById` used by some screens.
  Activity? findById(String id) => getById(id);

  Future<void> add(Activity a) async {
    await _box.put(a.id, a);
  }

  Future<void> update(Activity a) async {
    a.updatedAt = DateTime.now();
    await _box.put(a.id, a);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> upsert(Activity activity) async {
    activity.updatedAt = DateTime.now();
    await _box.put(activity.id, activity);
    notifyListeners();
  }

  /// Convenience upsert that accepts individual fields, building the Activity
  /// (or updating the existing one) under the hood. Returns the persisted id.
  Future<String> upsertWithFields({
    String? id,
    required String title,
    String description = '',
    required ActivityCategory category,
    int priority = 1,
    String status = 'pending',
    DateTime? dueDate,
    DateTime? reminderAt,
    GeoLocation? location,
    List<String>? imagePaths,
    String? generatedImageUrl,
    String notes = '',
    List<String>? tags,
    bool isFavorite = false,
    double? estimatedCost,
    String currency = 'USD',
  }) async {
    final now = DateTime.now();
    final String finalId = (id != null && id.isNotEmpty)
        ? id
        : now.microsecondsSinceEpoch.toString();

    final existing = getById(finalId);
    if (existing != null) {
      existing.title = title;
      existing.description = description;
      existing.category = category;
      existing.priority = priority;
      existing.status = status;
      existing.dueDate = dueDate;
      existing.reminderAt = reminderAt;
      existing.location = location;
      existing.imagePaths = imagePaths;
      existing.generatedImageUrl = generatedImageUrl;
      existing.notes = notes;
      existing.tags = tags;
      existing.isFavorite = isFavorite;
      existing.estimatedCost = estimatedCost;
      existing.currency = currency;
      existing.updatedAt = now;
      await existing.save();
      notifyListeners();
      return existing.id;
    }

    final activity = Activity(
      id: finalId,
      title: title,
      description: description,
      category: category,
      priority: priority,
      status: status,
      createdAt: now,
      dueDate: dueDate,
      reminderAt: reminderAt,
      location: location,
      imagePaths: imagePaths,
      generatedImageUrl: generatedImageUrl,
      notes: notes,
      tags: tags,
      isFavorite: isFavorite,
      estimatedCost: estimatedCost,
      currency: currency,
    );
    await upsert(activity);
    return activity.id;
  }

  Future<void> toggleComplete(String id) async {
    final a = getById(id);
    if (a == null) return;
    if (a.isCompleted) {
      a.status = 'pending';
      a.completedAt = null;
    } else {
      a.status = 'completed';
      a.completedAt = DateTime.now();
    }
    a.updatedAt = DateTime.now();
    await a.save();
  }

  Future<void> toggleFavorite(String id) async {
    final a = getById(id);
    if (a == null) return;
    a.isFavorite = !a.isFavorite;
    a.updatedAt = DateTime.now();
    await a.save();
  }

  @override
  void dispose() {
    _box.listenable().removeListener(_onBoxChanged);
    super.dispose();
  }
}
