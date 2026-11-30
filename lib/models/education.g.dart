// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'education.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Education _$EducationFromJson(Map<String, dynamic> json) => Education(
  id: json['id'] as String?,
  title: json['title'] as String,
  description: json['description'] as String,
  category: json['category'] as String,
  categoryDisplay: json['category_display'] as String?,
  logo: json['logo'] as String?,
  startedAt: DateTime.parse(json['started_at'] as String),
  endedAt: json['ended_at'] == null
      ? null
      : DateTime.parse(json['ended_at'] as String),
  isOngoing: json['is_ongoing'] as bool? ?? false,
);

Map<String, dynamic> _$EducationToJson(Education instance) => <String, dynamic>{
  'title': instance.title,
  'description': instance.description,
  'category': instance.category,
  'logo': instance.logo,
  'started_at': instance.startedAt.toIso8601String(),
  'ended_at': instance.endedAt?.toIso8601String(),
};
