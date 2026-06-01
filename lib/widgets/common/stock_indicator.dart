import 'package:flutter/material.dart';

import '../../config/theme.dart';
import '../../utils/constants.dart';

class StockIndicator extends StatelessWidget {
  const StockIndicator({super.key, required this.level});

  final String level;

  Color get _color {
    switch (level) {
      case StockLevel.critical:
        return AppTheme.error;
      case StockLevel.low:
        return AppTheme.warning;
      default:
        return AppTheme.success;
    }
  }

  String get _label {
    switch (level) {
      case StockLevel.critical:
        return 'Critical';
      case StockLevel.low:
        return 'Low';
      default:
        return 'Good';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          _label,
          style: TextStyle(
            color: _color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
