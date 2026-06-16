import 'package:hive/hive.dart';
import 'activity_category.dart';
import 'geo_location.dart';

part 'activity.g.dart';

@HiveType(typeId: 0)
class Activity extends HiveObject {
  Activity({
    required this.id,
    required this.title,
    required this.category,
    required this.createdAt,
    this.description = '',
    this.priority = 1,
    this.status = 'pending',
    this.dueDate,
    this.reminderAt,
    this.location,
    this.imagePaths,
    this.generatedImageUrl,
    this.notes = '',
    this.tags,
    this.isFavorite = false,
    this.completedAt,
    this.estimatedCost,
    this.currency = 'USD',
  });

  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  ActivityCategory category;

  @HiveField(4)
  int priority;

  @HiveField(5)
  String status;

  @HiveField(6)
  DateTime createdAt;

  @HiveField(7)
  DateTime? dueDate;

  @HiveField(8)
  DateTime? reminderAt;

  @HiveField(9)
  GeoLocation? location;

  @HiveField(10)
  List<String>? imagePaths;

  @HiveField(11)
  String? generatedImageUrl;

  @HiveField(12)
  String notes;

  @HiveField(13)
  List<String>? tags;

  @HiveField(14)
  bool isFavorite;

  @HiveField(15)
  DateTime? completedAt;

  @HiveField(16)
  double? estimatedCost;

  @HiveField(17)
  String currency;

  @HiveField(18)
  DateTime? updatedAt;

  bool get isCompleted => status == 'completed';
  bool get isPending => status == 'pending';
  bool get isInProgress => status == 'in_progress';
  bool get isCancelled => status == 'cancelled';
  bool get hasLocation => location != null;
  bool get hasImages =>
      (imagePaths != null && imagePaths!.isNotEmpty) ||
      (generatedImageUrl != null && generatedImageUrl!.isNotEmpty);

  String get priorityLabel {
    switch (priority) {
      case 0:
        return 'Low';
      case 2:
        return 'High';
      default:
        return 'Medium';
    }
  }

  String get statusLabel {
    switch (status) {
      case 'in_progress':
        return 'In Progress';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Pending';
    }
  }

  Activity copyWith({
    String? id,
    String? title,
    String? description,
    ActivityCategory? category,
    int? priority,
    String? status,
    DateTime? createdAt,
    DateTime? dueDate,
    DateTime? reminderAt,
    GeoLocation? location,
    List<String>? imagePaths,
    String? generatedImageUrl,
    String? notes,
    List<String>? tags,
    bool? isFavorite,
    DateTime? completedAt,
    double? estimatedCost,
    String? currency,
    DateTime? updatedAt,
  }) {
    return Activity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      reminderAt: reminderAt ?? this.reminderAt,
      location: location ?? this.location,
      imagePaths: imagePaths ?? this.imagePaths,
      generatedImageUrl: generatedImageUrl ?? this.generatedImageUrl,
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      isFavorite: isFavorite ?? this.isFavorite,
      completedAt: completedAt ?? this.completedAt,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      currency: currency ?? this.currency,
    )..updatedAt = updatedAt ?? DateTime.now();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category.name,
        'priority': priority,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
        'dueDate': dueDate?.toIso8601String(),
        'reminderAt': reminderAt?.toIso8601String(),
        'location': location?.toJson(),
        'imagePaths': imagePaths,
        'generatedImageUrl': generatedImageUrl,
        'notes': notes,
        'tags': tags,
        'isFavorite': isFavorite,
        'completedAt': completedAt?.toIso8601String(),
        'estimatedCost': estimatedCost,
        'currency': currency,
        'updatedAt': updatedAt?.toIso8601String(),
      };
}
