// review_local_ds.dart
// - Local persistence for doctor reviews
// - Hive backed storage

import 'package:hive_flutter/hive_flutter.dart';
import 'package:tpex_healthcare/data/models/review_model.dart';
import 'package:tpex_healthcare/domain/entities/review_entity.dart';

// ReviewLocalDataSource stores and reads doctor reviews locally using Hive.
//
// Storage approach:
// - Reviews are stored as a list under the key = doctorId
// - Each review is stored as JSON (ReviewModel.toJson)
class ReviewLocalDataSource {
  static const String _boxName = 'reviewsBox';

  // Opens the Hive box for storing reviews.
  Future<Box> _getBox() async {
    return Hive.openBox(_boxName);
  }

  // Retrieves a list of reviews for a given doctor.
  Future<List<ReviewEntity>> getReviewsForDoctor(String doctorId) async {
    // Load all reviews for a given doctor.
    try {
      final box = await _getBox();
      final List<dynamic> stored =
          box.get(doctorId, defaultValue: <dynamic>[]) as List<dynamic>;
      return stored
          .map((json) =>
              ReviewModel.fromJson(Map<String, dynamic>.from(json)).toEntity())
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      /// Exception.
      throw Exception('Failed to load reviews: $e');
    }
  }

  /// addReview.
  Future<void> addReview(ReviewEntity review) async {
    // Add a review by writing a new list back to Hive.
    try {
      final box = await _getBox();
      final existing = await getReviewsForDoctor(review.doctorId);
      final updated = [
        ReviewModel.fromEntity(review),
        ...existing.map(ReviewModel.fromEntity),
      ];
      await box.put(
        review.doctorId,
        updated.map((model) => model.toJson()).toList(),
      );
    } catch (e) {
      /// Exception.
      throw Exception('Failed to save review: $e');
    }
  }
}

