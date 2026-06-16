import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'activity_category.g.dart';

@HiveType(typeId: 4)
enum ActivityCategory {
  @HiveField(0)
  task,
  @HiveField(1)
  event,
  @HiveField(2)
  shopping,
  @HiveField(3)
  eat,
  @HiveField(4)
  watching,
  @HiveField(5)
  books,
  @HiveField(6)
  learning,
  @HiveField(7)
  travel,
}

extension ActivityCategoryX on ActivityCategory {
  String get label {
    switch (this) {
      case ActivityCategory.task:
        return 'Task';
      case ActivityCategory.event:
        return 'Event';
      case ActivityCategory.shopping:
        return 'Shopping';
      case ActivityCategory.eat:
        return 'Eat';
      case ActivityCategory.watching:
        return 'Watching';
      case ActivityCategory.books:
        return 'Books';
      case ActivityCategory.learning:
        return 'Learning';
      case ActivityCategory.travel:
        return 'Travel';
    }
  }

  IconData get icon {
    switch (this) {
      case ActivityCategory.task:
        return Icons.check_circle_outline;
      case ActivityCategory.event:
        return Icons.event;
      case ActivityCategory.shopping:
        return Icons.shopping_bag_outlined;
      case ActivityCategory.eat:
        return Icons.restaurant_outlined;
      case ActivityCategory.watching:
        return Icons.movie_outlined;
      case ActivityCategory.books:
        return Icons.menu_book_outlined;
      case ActivityCategory.learning:
        return Icons.school_outlined;
      case ActivityCategory.travel:
        return Icons.flight_takeoff;
    }
  }

  Color get color {
    switch (this) {
      case ActivityCategory.task:
        return const Color(0xFF4A90E2);
      case ActivityCategory.event:
        return const Color(0xFF9B59B6);
      case ActivityCategory.shopping:
        return const Color(0xFFE67E22);
      case ActivityCategory.eat:
        return const Color(0xFFE74C3C);
      case ActivityCategory.watching:
        return const Color(0xFF1ABC9C);
      case ActivityCategory.books:
        return const Color(0xFF34495E);
      case ActivityCategory.learning:
        return const Color(0xFF2ECC71);
      case ActivityCategory.travel:
        return const Color(0xFFF39C12);
    }
  }

  String get description {
    switch (this) {
      case ActivityCategory.task:
        return 'General to-do items and tasks';
      case ActivityCategory.event:
        return 'Events, appointments, gatherings';
      case ActivityCategory.shopping:
        return 'Shopping lists and wishlist items';
      case ActivityCategory.eat:
        return 'Restaurants, cafes, recipes, food';
      case ActivityCategory.watching:
        return 'Movies, series, shows to watch';
      case ActivityCategory.books:
        return 'Books to read and library';
      case ActivityCategory.learning:
        return 'Courses, skills, topics to learn';
      case ActivityCategory.travel:
        return 'Trips, destinations, itineraries';
    }
  }
}
