
import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    this.categoryDisplay,
    this.logo,
    required this.startedAt,
    this.endedAt,
    this.isOngoing = false,
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;

  final String title;
  final String description;
  final String category;

  @JsonKey(includeToJson: false)
  final String? categoryDisplay;

  final String? logo;
  final DateTime startedAt;
  final DateTime? endedAt;

  @JsonKey(includeToJson: false)
  final bool isOngoing;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
