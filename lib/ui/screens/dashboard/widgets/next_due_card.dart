import 'package:material_ui/material_ui.dart';
import 'package:shelfmate/models/loan.dart';
import 'package:shelfmate/services/date_formatter.dart';
import 'package:shelfmate/ui/common/borrower_avatar.dart';
import 'package:shelfmate/ui/common/category_badge.dart';
import 'package:shelfmate/ui/common/status_badge.dart';
import 'package:shelfmate/ui/theme/app_theme.dart';

class NextDueCard extends StatelessWidget {
  final Loan? loan;
  final VoidCallback? onReturn;

  const NextDueCard({
    super.key,
    required this.loan,
    this.onReturn,
  });

  @override
  Widget build(BuildContext context) {
    if (loan == null) {
      final returnedColors = AppTheme.urgencyColors(context, loan?.getUrgency() ?? .returned);
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardBackground(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.cardBorder(context)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: returnedColors.bg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle_outline_rounded,
                color: returnedColors.fg,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'All caught up!',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: AppTheme.textPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'No items currently out or due back.',
                    style: TextStyle(
                      color: AppTheme.textSecondary(context),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final urgency = loan!.getUrgency();
    final isOverdue = loan!.isOverdue();
    final urgencyColors = AppTheme.urgencyColors(context, urgency);
    final teal = AppTheme.brandTeal(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOverdue
              ? urgencyColors.fg.withValues(alpha: 0.4)
              : teal.withValues(alpha: 0.3),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: (isOverdue ? urgencyColors.fg : teal).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isOverdue ? Icons.warning_rounded : Icons.alarm_on_rounded,
                    size: 16,
                    color: isOverdue ? urgencyColors.fg : teal,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'NEXT ITEM DUE BACK',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: isOverdue ? urgencyColors.fg : teal,
                    ),
                  ),
                ],
              ),
              StatusBadge(urgency: urgency),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              BorrowerAvatar(
                name: loan!.borrowerName,
                radius: 20,
                urgency: urgency,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loan!.itemName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      loan!.borrowerName,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              CategoryBadge(category: loan!.itemCategory),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.subtleFill(context),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Expected: ${DateFormatter.formatDate(loan!.expectedReturnDate)} (${DateFormatter.formatRelativeDays(loan!.expectedReturnDate)})',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isOverdue
                          ? urgencyColors.fg
                          : AppTheme.textSecondary(context),
                    ),
                  ),
                ),
                if (onReturn != null)
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: onReturn,
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text('Return', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
