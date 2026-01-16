/// lib\presentation\widgets\loading_indicator.dart
///
/// Auto-generated documentation comments.
import 'package:flutter/material.dart';

/// LoadingIndicator.
class LoadingIndicator extends StatelessWidget {
  final double size;
  final double strokeWidth;
  final Color? color;

  /// LoadingIndicator.
  const LoadingIndicator({
    super.key,
    this.size = 24.0,
    this.strokeWidth = 2.0,
    this.color,
  });

  @override
  /// build.
  Widget build(BuildContext context) {
    /// Center.
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: CircularProgressIndicator(
          strokeWidth: strokeWidth,
          valueColor: AlwaysStoppedAnimation<Color>(
            color ?? Theme.of(context).primaryColor,
          ),
        ),
      ),
    );
  }
}
