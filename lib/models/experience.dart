import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// Label for each category value accepted by ExperienceSerializer.
const Map<String, String> experienceCategoryLabels = {
  'internship': 'Magang',
  'part-time': 'Part-time',
  'full-time': 'Full-time',
  'freelance': 'Freelance',
  'research': 'Research',
  'volunteer': 'Volunteer',
};

/// Human-readable period, for example "2025-01-01 - Present".
String experiencePeriod(Experience experience) {
  return '${experience.startedAt} - ${experience.endedAt ?? 'Present'}';
}

/// Portfolio experience synchronized with the Django REST Framework API.
///
/// Field names follow ExperienceSerializer in main/serializers.py.
/// Dates are YYYY-MM-DD strings because DRF's DateField rejects datetime strings.
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    required this.title,
    required this.description,
    required this.startedAt,
    this.category = 'full-time',
    this.thumbnail = '',
    this.endedAt,
    this.id,
    this.isOngoing = false,
    this.starCount = 0,
    this.isStarred = false,
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;

  final String title;
  final String description;
  final String category;

  @JsonKey(defaultValue: '')
  final String thumbnail;

  final String startedAt;
  final String? endedAt;

  // Read-only fields computed by the server. Never sent in request bodies.
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isOngoing;

  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;

  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isStarred;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
