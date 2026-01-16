// review_entity.dart
// - Review entity class
// - Doctor review definition
//
// ReviewEntity represents a patient review for a doctor.
// It is used by the UI to display rating/comments and by repositories
// to store/fetch review data.

import 'package:equatable/equatable.dart';

/// ReviewEntity.
class ReviewEntity extends Equatable {
  final String id;
  final String doctorId;
  final String userName;
  final double rating;
  final String comment;
  final DateTime createdAt;

  /// ReviewEntity.
  const ReviewEntity({
    required this.id,
    required this.doctorId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        doctorId,
        userName,
        rating,
        comment,
        createdAt,
      ];
}

