// review_model.dart
// - Review data model
// - JSON serialization & conversion

// ReviewModel is the data-layer representation of a review.
// It extends ReviewEntity so it can be used anywhere the domain entity is used.
//
// It provides:
// - fromJson/toJson for storage or API
// - fromEntity/toEntity helpers

import 'package:tpex_healthcare/domain/entities/review_entity.dart';

/// ReviewModel.
class ReviewModel extends ReviewEntity {
  /// ReviewModel.
  const ReviewModel({
    required super.id,
    required super.doctorId,
    required super.userName,
    required super.rating,
    required super.comment,
    required super.createdAt,
  });

  factory ReviewModel.fromEntity(ReviewEntity entity) {
    /// ReviewModel.
    return ReviewModel(
      id: entity.id,
      doctorId: entity.doctorId,
      userName: entity.userName,
      rating: entity.rating,
      comment: entity.comment,
      createdAt: entity.createdAt,
    );
  }

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    /// ReviewModel.
    return ReviewModel(
      id: json['id'] as String,
      doctorId: json['doctorId'] as String,
      userName: json['userName'] as String,
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  /// toJson.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'doctorId': doctorId,
      'userName': userName,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// toEntity.
  ReviewEntity toEntity() {
    /// ReviewEntity.
    return ReviewEntity(
      id: id,
      doctorId: doctorId,
      userName: userName,
      rating: rating,
      comment: comment,
      createdAt: createdAt,
    );
  }
}

