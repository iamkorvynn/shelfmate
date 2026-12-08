import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shelfmate/models/category.dart';
import 'package:shelfmate/models/loan.dart';
import 'package:shelfmate/models/loan_status.dart';
import 'package:shelfmate/services/date_formatter.dart';
import 'package:shelfmate/state/app_state.dart';
import 'package:shelfmate/ui/common/category_badge.dart';
import 'package:shelfmate/ui/common/empty_state_view.dart';
import 'package:shelfmate/ui/common/shelf_app_bar.dart';
import 'package:shelfmate/ui/screens/items/lend_item_sheet.dart';
import 'package:shelfmate/ui/theme/app_theme.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  int? _selectedMonthIndex;

  List<_MonthlyCount> _computeMonthlyLends(List<Loan> allLoans) {
    final now = DateTime.now();
    final buckets = <_MonthlyCount>[];
    for (var offset = 5; offset >= 0; offset--) {
      final monthDate = DateTime(now.year, now.month - offset, 1);
      final count = allLoans.where((loan) {
        return loan.lentDate.year == monthDate.year &&
            loan.lentDate.month == monthDate.month;
      }).length;
      buckets.add(_MonthlyCount(
        label: DateFormat('MMM').format(monthDate),
        count: count,
      ));
    }
    return buckets;
  }

  List<_ItemLendCount> _computeTopItems(List<Loan> allLoans) {
    final map = <String, _ItemLendCount>{};
    for (final loan in allLoans) {
      final name = loan.itemName.trim();
      if (name.isEmpty) continue;
      final existing = map[name];
      if (existing == null) {
        map[name] = _ItemLendCount(
          name: name,
          category: loan.itemCategory,
          count: 1,
        );
      } else {
        map[name] = _ItemLendCount(
          name: name,
          category: existing.category,
          count: existing.count + 1,
        );
      }
    }
    final list = map.values.toList()
      ..sort((a, b) => b.count.compareTo(a.count));
    return list.take(4).toList();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    final stats = appState.appStats;
    final dashStats = appState.dashboardStats;

    if (dashStats.totalLentEver == 0) {
      return Scaffold(
        appBar: ShelfAppBar(
          title: 'Lending Statistics',
          onSettingsTap: () => appState.setNavIndex(4),
        ),
        body: EmptyStateView(
          icon: Icons.bar_chart_rounded,
          title: 'No Stats Yet',
          message:
              'Lend some items to see stats like most-borrowed items, top borrowers, and return rates.',
          buttonText: 'Lend an Item',
          onButtonPressed: () => LendItemSheet.show(context),
        ),
      );
    }

    final allLoans = [...appState.activeLoans, ...appState.returnedLoans];
    final monthly = _computeMonthlyLends(allLoans);
    final topItems = _computeTopItems(allLoans);
    final selectedIdx =
        (_selectedMonthIndex != null && _selectedMonthIndex! < monthly.length)
            ? _selectedMonthIndex!
            : monthly.length - 1;

    final teal = AppTheme.brandTeal(context);
    final tealBg = AppTheme.brandTealContainer(context);
    final dueSoonColor = AppTheme.urgencyColors(context, DueUrgency.dueSoon).fg;
    final overdueColor = AppTheme.urgencyColors(context, DueUrgency.overdue).fg;
    final returnedColors = AppTheme.urgencyColors(context, DueUrgency.returned);

    return Scaffold(
      appBar: ShelfAppBar(
        title: 'Lending Statistics',
        onSettingsTap: () => appState.setNavIndex(4),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stitch Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lending Stats',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Activity & return performance',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBackground(context),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppTheme.cardBorder(context)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_today_rounded, size: 14, color: teal),
                      const SizedBox(width: 6),
                      Text(
                        'Last 6 mo',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // 1) Totals Row (3 compact cards)
            Row(
              children: [
                Expanded(
                  child: _TotalStatTile(
                    icon: Icons.swap_horiz_rounded,
                    iconBg: tealBg,
                    iconFg: teal,
                    value: dashStats.totalLentEver.toString(),
                    label: 'Total Lent',
                    valueColor: AppTheme.textPrimary(context),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TotalStatTile(
                    icon: Icons.schedule_rounded,
                    iconBg: AppTheme.urgencyColors(context, DueUrgency.dueSoon).bg,
                    iconFg: dueSoonColor,
                    value: dashStats.outNow.toString(),
                    label: 'Currently Out',
                    valueColor: teal,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TotalStatTile(
                    icon: Icons.check_circle_outline_rounded,
                    iconBg: returnedColors.bg,
                    iconFg: returnedColors.fg,
                    value: stats.totalReturnedCount.toString(),
                    label: 'Returned',
                    valueColor: AppTheme.textPrimary(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // 2) Return-Rate Ring Card
            _buildOnTimeRateCard(
              context,
              rate: stats.onTimeReturnRate,
              totalReturned: stats.totalReturnedCount,
              onTimeCount: stats.onTimeReturnedCount,
              teal: teal,
              overdueColor: overdueColor,
            ),
            const SizedBox(height: 14),

            // 3) Monthly Lends Bar Chart Card
            _buildMonthlyChartCard(
              context,
              monthly: monthly,
              selectedIndex: selectedIdx,
              teal: teal,
              tealBg: tealBg,
            ),
            const SizedBox(height: 14),

            // 4) Most-Lent Items Card
            if (topItems.isNotEmpty) ...[
              _buildMostLentItemsCard(context, topItems, teal, tealBg),
              const SizedBox(height: 18),
            ],

            // Highlights Section
            Text(
              'Lending Highlights',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary(context),
              ),
            ),
            const SizedBox(height: 10),

            _buildHighlightTile(
              context: context,
              icon: Icons.star_rounded,
              iconColor: dueSoonColor,
              title: 'Most-Borrowed Item',
              mainText: stats.mostBorrowedItemName ?? 'None',
              subText: stats.mostBorrowedItemCount > 0
                  ? 'Borrowed ${stats.mostBorrowedItemCount} time${stats.mostBorrowedItemCount == 1 ? '' : 's'}'
                  : 'No loans yet',
            ),
            const SizedBox(height: 8),

            _buildHighlightTile(
              context: context,
              icon: Icons.person_pin_rounded,
              iconColor: teal,
              title: 'Most Frequent Borrower',
              mainText: stats.mostFrequentBorrowerName ?? 'None',
              subText: stats.mostFrequentBorrowerCount > 0
                  ? 'Borrowed ${stats.mostFrequentBorrowerCount} time${stats.mostFrequentBorrowerCount == 1 ? '' : 's'}'
                  : 'No loans yet',
            ),
            const SizedBox(height: 8),

            _buildHighlightTile(
              context: context,
              icon: Icons.timelapse_rounded,
              iconColor: AppTheme.accentColor,
              title: 'Longest Outstanding Loan',
              mainText: stats.longestOutstandingLoan != null
                  ? stats.longestOutstandingLoan!.itemName
                  : 'None',
              subText: stats.longestOutstandingLoan != null
                  ? 'With ${stats.longestOutstandingLoan!.borrowerName} (${DateFormatter.formatDuration(stats.longestOutstandingDays)})'
                  : 'No active loans out',
            ),
            const SizedBox(height: 18),

            // Loans Per Category Breakdown
            Text(
              'Loans per Category',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary(context),
              ),
            ),
            const SizedBox(height: 10),
            _buildCategoryBreakdownCard(context, stats),
            const SizedBox(height: 18),

            // General Summary
            Text(
              'General Summary',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary(context),
              ),
            ),
            const SizedBox(height: 10),
            _buildGeneralSummaryCard(context, stats),
          ],
        ),
      ),
    );
  }

  Widget _buildOnTimeRateCard(
    BuildContext context, {
    required double rate,
    required int totalReturned,
    required int onTimeCount,
    required Color teal,
    required Color overdueColor,
  }) {
    final lateCount = (totalReturned - onTimeCount).clamp(0, totalReturned);
    final onTimeFraction = totalReturned > 0 ? (onTimeCount / totalReturned) : 1.0;
    final lateFraction = totalReturned > 0 ? (lateCount / totalReturned) : 0.0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ON-TIME RETURN RATE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: teal,
                ),
              ),
              Text(
                totalReturned > 0
                    ? '$onTimeCount of $totalReturned returned'
                    : 'No returns yet',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 92,
                height: 92,
                child: CustomPaint(
                  painter: _ReturnRateRingPainter(
                    progress: totalReturned > 0 ? (rate / 100.0).clamp(0.0, 1.0) : 1.0,
                    activeColor: teal,
                    trackColor: AppTheme.subtleFill(context),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${rate.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary(context),
                          ),
                        ),
                        Text(
                          'On time',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textSecondary(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: teal,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Returned on time',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textPrimary(context),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '$onTimeCount',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: onTimeFraction,
                        minHeight: 6,
                        backgroundColor: AppTheme.subtleFill(context),
                        valueColor: AlwaysStoppedAnimation<Color>(teal),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: overdueColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Returned late',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textPrimary(context),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '$lateCount',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: overdueColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: lateFraction,
                        minHeight: 6,
                        backgroundColor: AppTheme.subtleFill(context),
                        valueColor: AlwaysStoppedAnimation<Color>(overdueColor),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyChartCard(
    BuildContext context, {
    required List<_MonthlyCount> monthly,
    required int selectedIndex,
    required Color teal,
    required Color tealBg,
  }) {
    final maxCount = monthly.fold<int>(
      1,
      (maxVal, item) => item.count > maxVal ? item.count : maxVal,
    );
    final selected = monthly[selectedIndex];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Monthly Lends',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary(context),
                    ),
                  ),
                  Text(
                    'Items lent per month',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary(context),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: tealBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${selected.label}: ${selected.count} ${selected.count == 1 ? 'item' : 'items'}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: teal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 132,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(monthly.length, (i) {
                final item = monthly[i];
                final isSelected = i == selectedIndex;
                final barHeight = maxCount > 0
                    ? math.max(8.0, (item.count / maxCount) * 80.0)
                    : 8.0;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedMonthIndex = i),
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${item.count}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w600,
                            color: isSelected
                                ? teal
                                : AppTheme.textSecondary(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 26,
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? teal
                                : teal.withValues(alpha: 0.45),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(8),
                              bottom: Radius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? teal
                                : AppTheme.textSecondary(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMostLentItemsCard(
    BuildContext context,
    List<_ItemLendCount> topItems,
    Color teal,
    Color tealBg,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder(context)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Most-Lent Items',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary(context),
                ),
              ),
              Text(
                'Top ${topItems.length}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < topItems.length; i++) ...[
            if (i > 0) const Divider(height: 16),
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: tealBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(topItems[i].category.icon, size: 20, color: teal),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        topItems[i].name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary(context),
                        ),
                      ),
                      Text(
                        topItems[i].category.displayName,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: tealBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${topItems[i].count} ${topItems[i].count == 1 ? 'lend' : 'lends'}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: teal,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHighlightTile({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String mainText,
    required String subText,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder(context)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  mainText,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary(context),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subText,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary(context),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBreakdownCard(BuildContext context, dynamic stats) {
    final Map<ItemCategory, int> categoryCounts = stats.loansPerCategory;
    final totalLoans = categoryCounts.values.fold<int>(0, (sum, val) => sum + val);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder(context)),
      ),
      child: Column(
        children: ItemCategory.values.map((cat) {
          final count = categoryCounts[cat] ?? 0;
          final pct = totalLoans > 0 ? (count / totalLoans) : 0.0;

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CategoryBadge(category: cat),
                    Text(
                      '$count loan${count == 1 ? '' : 's'} (${(pct * 100).toStringAsFixed(0)}%)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 6,
                    backgroundColor: AppTheme.subtleFill(context),
                    valueColor: AlwaysStoppedAnimation<Color>(cat.color),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGeneralSummaryCard(BuildContext context, dynamic stats) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder(context)),
      ),
      child: Column(
        children: [
          _buildSummaryRow(
            context: context,
            label: 'Average Loan Duration',
            value: DateFormatter.formatDuration(
              (stats.averageLoanDurationDays as double).round(),
            ),
          ),
          const Divider(height: 20),
          _buildSummaryRow(
            context: context,
            label: 'Registered Friends',
            value: stats.totalUniqueBorrowers.toString(),
          ),
          const Divider(height: 20),
          _buildSummaryRow(
            context: context,
            label: 'Cataloged Items',
            value: stats.totalUniqueItems.toString(),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow({
    required BuildContext context,
    required String label,
    required String value,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, color: AppTheme.textSecondary(context)),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary(context),
          ),
        ),
      ],
    );
  }
}

class _TotalStatTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String value;
  final String label;
  final Color valueColor;

  const _TotalStatTile({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.value,
    required this.label,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: iconFg),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppTheme.textSecondary(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReturnRateRingPainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color trackColor;

  _ReturnRateRingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 9.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ReturnRateRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}

class _MonthlyCount {
  final String label;
  final int count;

  const _MonthlyCount({required this.label, required this.count});
}

class _ItemLendCount {
  final String name;
  final ItemCategory category;
  final int count;

  const _ItemLendCount({
    required this.name,
    required this.category,
    required this.count,
  });
}
