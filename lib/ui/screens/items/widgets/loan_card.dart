import 'package:material_ui/material_ui.dart';
import 'package:shelfmate/models/loan.dart';
import 'package:shelfmate/models/loan_status.dart';
import 'package:shelfmate/services/date_formatter.dart';
import 'package:shelfmate/ui/common/category_badge.dart';
import 'package:shelfmate/ui/common/status_badge.dart';
import 'package:shelfmate/ui/theme/app_theme.dart';

class LoanCard extends StatelessWidget {
  final Loan loan;
  final VoidCallback? onReturn;
  final VoidCallback? onLendAgain;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const LoanCard({
    super.key,
    required this.loan,
    this.onReturn,
    this.onLendAgain,
    this.onDelete,
    this.onTap,
  });

  String _pillLabel(DueUrgency urgency) {
    switch (urgency) {
      case DueUrgency.overdue:
        return 'Overdue ${loan.daysOverdue()}d';
      case DueUrgency.dueToday:
        return 'Due today';
      case DueUrgency.dueTomorrow:
        return 'Due tomorrow';
      case DueUrgency.dueSoon:
      case DueUrgency.onSchedule:
        return 'Due ${DateFormatter.formatDate(loan.expectedReturnDate, short: true)}';
      case DueUrgency.returned:
        return 'Returned';
    }
  }

  @override
  Widget build(BuildContext context) {
    final urgency = loan.getUrgency();
    final isOut = loan.isOut;
    final urgencyColors = AppTheme.urgencyColors(context, urgency);
    final teal = AppTheme.brandTeal(context);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stitch row: category icon badge + item/borrower info + urgency pill
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: urgencyColors.bg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      loan.itemCategory.icon,
                      size: 22,
                      color: urgencyColors.fg,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loan.itemName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          loan.borrowerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
                  StatusBadge(
                    urgency: urgency,
                    customLabel: _pillLabel(urgency),
                  ),
                ],
              ),

              if (loan.itemNotes != null && loan.itemNotes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  loan.itemNotes!,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary(context),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      isOut
                          ? 'Lent ${DateFormatter.formatDate(loan.lentDate, short: true)} · ${DateFormatter.formatRelativeDays(loan.expectedReturnDate)}'
                          : 'Out ${DateFormatter.formatDate(loan.lentDate, short: true)} → ${DateFormatter.formatDate(loan.returnedDate, short: true)} (${DateFormatter.formatDuration(loan.totalDaysOut())})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isOut && loan.isOverdue() ? FontWeight.w600 : FontWeight.w500,
                        color: isOut && loan.isOverdue()
                            ? urgencyColors.fg
                            : AppTheme.textSecondary(context),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CategoryBadge(category: loan.itemCategory),
                ],
              ),

              if (loan.notes != null && loan.notes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.urgencyColors(context, DueUrgency.dueSoon).bg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.notes_rounded,
                        size: 14,
                        color: AppTheme.urgencyColors(context, DueUrgency.dueSoon).fg,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          loan.notes!,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.urgencyColors(context, DueUrgency.dueSoon).fg,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              if (onDelete != null || (isOut && onReturn != null) || (!isOut && onLendAgain != null)) ...[
                const SizedBox(height: 10),
                const Divider(height: 1),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (onDelete != null) ...[
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20),
                        color: AppTheme.textSecondary(context),
                        tooltip: 'Delete Loan',
                        visualDensity: VisualDensity.compact,
                        onPressed: onDelete,
                      ),
                      const Spacer(),
                    ],
                    if (isOut && onReturn != null)
                      OutlinedButton.icon(
                        onPressed: onReturn,
                        icon: const Icon(Icons.check_rounded, size: 16),
                        label: const Text('Mark Returned', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: teal,
                          side: BorderSide(color: AppTheme.cardBorder(context)),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    if (!isOut && onLendAgain != null)
                      OutlinedButton.icon(
                        onPressed: onLendAgain,
                        icon: const Icon(Icons.refresh_rounded, size: 16),
                        label: const Text('Lend Again', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: teal,
                          side: BorderSide(color: AppTheme.cardBorder(context)),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
