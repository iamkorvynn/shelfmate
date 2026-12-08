import 'package:material_ui/material_ui.dart';
import '../../models/loan_status.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final DueUrgency urgency;
  final String? customLabel;

  const StatusBadge({
    super.key,
    required this.urgency,
    this.customLabel,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.urgencyColors(context, urgency);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(urgency.icon, size: 14, color: colors.fg),
          const SizedBox(width: 4),
          Text(
            customLabel ?? urgency.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colors.fg,
            ),
          ),
        ],
      ),
    );
  }
}
