import 'package:material_ui/material_ui.dart';
import '../../../models/loan.dart';
import '../../../models/loan_status.dart';
import '../../../services/date_formatter.dart';
import '../../../state/app_state.dart';
import '../../common/borrower_avatar.dart';
import '../../common/empty_state_view.dart';
import '../../common/metric_card.dart';
import '../../common/shelf_app_bar.dart';
import '../../common/status_badge.dart';
import '../../theme/app_theme.dart';
import '../items/lend_item_sheet.dart';
import '../items/mark_returned_dialog.dart';
import 'widgets/next_due_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _duePillLabel(Loan loan) {
    final urgency = loan.getUrgency();
    switch (urgency) {
      case DueUrgency.overdue:
        final days = loan.daysOverdue();
        return 'Overdue ${days}d';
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

  List<_ActivityEvent> _buildRecentActivity(
    List<Loan> activeLoans,
    List<Loan> returnedLoans,
  ) {
    final events = <_ActivityEvent>[];
    for (final loan in activeLoans) {
      events.add(_ActivityEvent(
        loan: loan,
        isReturn: false,
        timestamp: loan.lentDate,
      ));
    }
    for (final loan in returnedLoans) {
      events.add(_ActivityEvent(
        loan: loan,
        isReturn: true,
        timestamp: loan.returnedDate ?? loan.lentDate,
      ));
    }
    events.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return events.take(4).toList();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    final stats = appState.dashboardStats;
    final activeLoans = appState.activeLoans;
    final returnedLoans = appState.returnedLoans;

    if (appState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (stats.totalLentEver == 0 && activeLoans.isEmpty) {
      return Scaffold(
        appBar: ShelfAppBar(
          title: 'ShelfMate',
          onSettingsTap: () => appState.setNavIndex(4),
        ),
        body: EmptyStateView(
          icon: Icons.menu_book_rounded,
          title: 'Welcome to ShelfMate',
          message:
              'Track what you lend, to whom, and when it is coming back.\nStart by lending your first item!',
          buttonText: 'Lend an Item',
          onButtonPressed: () => LendItemSheet.show(context),
        ),
      );
    }

    final dueSoonList = List<Loan>.from(activeLoans)
      ..sort((a, b) => a.expectedReturnDate.compareTo(b.expectedReturnDate));
    final recentActivity = _buildRecentActivity(activeLoans, returnedLoans);

    final teal = AppTheme.brandTeal(context);
    final dueSoonColor = AppTheme.urgencyColors(context, DueUrgency.dueSoon).fg;
    final overdueColor = AppTheme.urgencyColors(context, DueUrgency.overdue).fg;
    final neutralColor = AppTheme.textSecondary(context);

    return Scaffold(
      appBar: ShelfAppBar(
        title: 'ShelfMate',
        onSettingsTap: () => appState.setNavIndex(4),
      ),
      body: RefreshIndicator(
        onRefresh: () => appState.reload(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(top: 8, bottom: 96),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 3-Column Summary Cards Row (Stitch layout)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                child: Row(
                  children: [
                    Expanded(
                      child: MetricCard(
                        title: 'Out Now',
                        value: stats.outNow.toString(),
                        icon: Icons.outbound_rounded,
                        color: teal,
                        subtitle: stats.outNow == 1 ? '1 item' : '${stats.outNow} items',
                        onTap: () => appState.setNavIndex(1),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: MetricCard(
                        title: 'Due Soon',
                        value: stats.dueSoon.toString(),
                        icon: Icons.schedule_rounded,
                        color: dueSoonColor,
                        subtitle: stats.dueSoon == 1 ? '1 item' : '${stats.dueSoon} items',
                        onTap: () => appState.setNavIndex(1),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: MetricCard(
                        title: 'Overdue',
                        value: stats.overdue.toString(),
                        icon: Icons.warning_amber_rounded,
                        color: stats.overdue > 0 ? overdueColor : neutralColor,
                        borderColor: stats.overdue > 0
                            ? overdueColor.withValues(alpha: 0.35)
                            : null,
                        subtitle: stats.overdue == 1 ? '1 item' : '${stats.overdue} items',
                        onTap: () => appState.setNavIndex(1),
                      ),
                    ),
                  ],
                ),
              ),

              // Compact Total Lent Ever banner linking to Stats
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                child: InkWell(
                  onTap: () => appState.setNavIndex(3),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.cardBackground(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.cardBorder(context)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.brandTealContainer(context),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.history_rounded, size: 18, color: teal),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Total Lent Ever',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary(context),
                            ),
                          ),
                        ),
                        Text(
                          '${stats.totalLentEver}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: teal,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.chevron_right, size: 18, color: neutralColor),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 6),

              // Next due item highlight
              NextDueCard(
                loan: stats.nextItemDueBack,
                onReturn: stats.nextItemDueBack != null
                    ? () async {
                        final returnDate = await MarkReturnedDialog.show(
                          context,
                          stats.nextItemDueBack!,
                        );
                        if (returnDate != null) {
                          await appState.markReturned(
                            stats.nextItemDueBack!.id!,
                            returnDate,
                          );
                        }
                      }
                    : null,
              ),

              // Due soon / Active Loans Section
              if (dueSoonList.isNotEmpty) ...[
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Due soon',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary(context),
                        ),
                      ),
                      TextButton(
                        onPressed: () => appState.setNavIndex(1),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          visualDensity: VisualDensity.compact,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'View all',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: teal,
                              ),
                            ),
                            Icon(Icons.chevron_right, size: 16, color: teal),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                ...dueSoonList.take(5).map((loan) {
                  final urgency = loan.getUrgency();
                  final isOverdue = loan.isOverdue();
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                    child: InkWell(
                      onTap: () async {
                        final returnDate = await MarkReturnedDialog.show(context, loan);
                        if (returnDate != null) {
                          await appState.markReturned(loan.id!, returnDate);
                        }
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.cardBackground(context),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isOverdue
                                ? overdueColor.withValues(alpha: 0.35)
                                : AppTheme.cardBorder(context),
                          ),
                        ),
                        child: Row(
                          children: [
                            BorrowerAvatar(
                              name: loan.borrowerName,
                              radius: 20,
                              urgency: urgency,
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
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textPrimary(context),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Lent to ${loan.borrowerName}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusBadge(
                              urgency: urgency,
                              customLabel: _duePillLabel(loan),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],

              // Recent Activity Feed (Stitch layout)
              if (recentActivity.isNotEmpty) ...[
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                  child: Text(
                    'Recent activity',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary(context),
                    ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBackground(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.cardBorder(context)),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < recentActivity.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        _ActivityRow(event: recentActivity[i]),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => LendItemSheet.show(context),
        icon: const Icon(Icons.add),
        label: const Text('Lend Item'),
      ),
    );
  }
}

class _ActivityEvent {
  final Loan loan;
  final bool isReturn;
  final DateTime timestamp;

  const _ActivityEvent({
    required this.loan,
    required this.isReturn,
    required this.timestamp,
  });
}

class _ActivityRow extends StatelessWidget {
  final _ActivityEvent event;

  const _ActivityRow({required this.event});

  @override
  Widget build(BuildContext context) {
    final colors = event.isReturn
        ? AppTheme.urgencyColors(context, DueUrgency.returned)
        : AppTheme.urgencyColors(context, DueUrgency.onSchedule);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: colors.bg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              event.isReturn
                  ? Icons.check_circle_outline_rounded
                  : Icons.outbound_rounded,
              size: 18,
              color: colors.fg,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.isReturn
                      ? '${event.loan.borrowerName} returned ${event.loan.itemName}'
                      : 'Lent ${event.loan.itemName} to ${event.loan.borrowerName}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormatter.formatDate(event.timestamp, short: true),
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
