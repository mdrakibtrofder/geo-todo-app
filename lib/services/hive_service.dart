import 'package:hive_flutter/hive_flutter.dart';

import '../config/app_config.dart';
import '../models/activity.dart';
import '../models/activity_category.dart';
import '../models/geo_location.dart';

class HiveService {
  HiveService._();
  static final HiveService instance = HiveService._();

  bool _initialized = false;
  bool get isInitialized => _initialized;

  late Box<Activity> activitiesBox;
  late Box settingsBox;

  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ActivityAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(GeoLocationAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(ActivityCategoryAdapter());
    }

    activitiesBox =
        await Hive.openBox<Activity>(AppConfig.activitiesBoxName);
    settingsBox = await Hive.openBox(AppConfig.settingsBoxName);

    _initialized = true;
  }

  Future<void> close() async {
    await Hive.close();
    _initialized = false;
  }

  Future<void> clearAllActivities() async {
    await activitiesBox.clear();
  }
}
