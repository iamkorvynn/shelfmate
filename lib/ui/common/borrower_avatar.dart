import 'package:material_ui/material_ui.dart';
import '../../models/loan_status.dart';
import '../theme/app_theme.dart';

/// Circular initials avatar for borrowers, matching Stitch borrower rows
/// and borrower detail header.
class BorrowerAvatar extends StatelessWidget {
  final String name;
  final double radius;
  final DueUrgency? urgency;

  const BorrowerAvatar({
    super.key,
    required this.name,
    this.radius = 20,
    this.urgency,
  });

  static String initialsFor(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final word = parts.first;
      return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;

    if (urgency != null) {
      final colors = AppTheme.urgencyColors(context, urgency!);
      bg = colors.bg;
      fg = colors.fg;
    } else {
      bg = AppTheme.brandTealContainer(context);
      fg = AppTheme.brandTeal(context);
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: bg,
      child: Text(
        initialsFor(name),
        style: TextStyle(
          fontSize: radius * 0.68,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
