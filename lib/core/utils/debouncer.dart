/// lib\core\utils\debouncer.dart
///
/// Auto-generated documentation comments.
import 'dart:async';
import 'package:flutter/foundation.dart';

// Debouncer helps delay an action until the user stops triggering it.
//
// Common use case: search input.
// Instead of calling an API on every keystroke, you wait for a short delay
// and only run the action once the user pauses typing.
class Debouncer {
  final int milliseconds;
  Timer? _timer;

  Debouncer({required this.milliseconds});

  /// run.
  void run(VoidCallback action) {
    // Cancel the previous timer and schedule a new one.
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }

  /// dispose.
  void dispose() {
    // Cancel any pending action.
    _timer?.cancel();
  }
}
