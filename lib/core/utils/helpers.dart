// helpers.dart
// - Helper functions
// - Utility methods
// - Common helper utilities
import 'dart:convert';
import 'package:flutter/services.dart';

// Helpers contains small utility functions that are used in multiple places.
//
// In this project, it is mainly used to load JSON files from the assets folder
// and parse them into Dart objects.
class Helpers {
  /// Load JSON data from assets using rootBundle
  /// 
  /// [assetPath] - Path to the JSON file in assets folder
  /// Returns the JSON data as a String
  static Future<String> loadJsonFromAssets(String assetPath) async {
    try {
      return await rootBundle.loadString(assetPath);
    } catch (e) {
      /// Exception.
      throw Exception('Failed to load JSON from assets: $assetPath. Error: $e');
    }
  }

  /// Parse JSON string to List of Maps
  /// 
  /// [jsonString] - JSON string to parse
  /// Returns List of Map with String keys and dynamic values
  static List<Map<String, dynamic>> parseJsonList(String jsonString) {
    try {
      final jsonData = json.decode(jsonString) as List;
      return jsonData.cast<Map<String, dynamic>>();
    } catch (e) {
      /// Exception.
      throw Exception('Failed to parse JSON: $e');
    }
  }

  /// Load and parse JSON from assets in one step
  /// 
  /// [assetPath] - Path to the JSON file in assets folder
  /// Returns parsed List of Map with String keys and dynamic values
  static Future<List<Map<String, dynamic>>> loadAndParseJson(String assetPath) async {
    final jsonString = await loadJsonFromAssets(assetPath);
    /// parseJsonList.
    return parseJsonList(jsonString);
  }
}
