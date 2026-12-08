import 'package:material_ui/material_ui.dart';
import 'package:shelfmate/models/borrower.dart';
import 'package:shelfmate/models/loan.dart';
import 'package:shelfmate/models/loan_status.dart';
import 'package:shelfmate/services/date_formatter.dart';
import 'package:shelfmate/state/app_state.dart';
import 'package:shelfmate/ui/common/borrower_avatar.dart';
import 'package:shelfmate/ui/common/empty_state_view.dart';
import 'package:shelfmate/ui/common/shelf_app_bar.dart';
import 'package:shelfmate/ui/common/status_badge.dart';
import 'package:shelfmate/ui/theme/app_theme.dart';
import 'borrower_detail_screen.dart';
import 'widgets/add_borrower_dialog.dart';

class BorrowersScreen extends StatefulWidget {
  const BorrowersScreen({super.key});

  @override
  State<BorrowersScreen> createState() => _BorrowersScreenState();
}

class _BorrowersScreenState extends State<BorrowersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Borrower> _filterBorrowers(List<Borrower> borrowers) {
    if (_searchQuery.isEmpty) return borrowers;
    return borrowers.where((b) {
      final nameMatch = b.name.toLowerCase().contains(_searchQuery);
      final phoneMatch = b.phone?.toLowerCase().contains(_searchQuery) ?? false;
      return nameMatch || phoneMatch;
    }).toList();
  }

  Loan? _nextLoanForBorrower(List<Loan> activeLoans, int? borrowerId) {
    if (borrowerId == null) return null;
    final matching = activeLoans.where((l) => l.borrowerId == borrowerId).toList();
    if (matching.isEmpty) return null;
    matching.sort((a, b) => a.expectedReturnDate.compareTo(b.expectedReturnDate));
    return matching.first;
  }

  String _dueLabelForLoan(Loan loan) {
    final urgency = loan.getUrgency();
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
        return 'All returned';
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    final borrowers = _filterBorrowers(appState.borrowers);

    return Scaffold(
      appBar: ShelfAppBar(
        title: 'Friends & Borrowers',
        onSettingsTap: () => appState.setNavIndex(4),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search borrowers...',
                prefixIcon: Icon(
                  Icons.search,
                  size: 20,
                  color: AppTheme.textSecondary(context),
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          if (borrowers.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Borrowers',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary(context),
                    ),
                  ),
                  Text(
                    '${borrowers.length} ${borrowers.length == 1 ? 'borrower' : 'borrowers'}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textSecondary(context),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: borrowers.isEmpty
                ? EmptyStateView(
                    icon: Icons.people_outline_rounded,
                    title: _searchQuery.isNotEmpty
                        ? 'No matching friends'
                        : 'No friends added yet',
                    message: _searchQuery.isNotEmpty
                        ? 'Try a different search term.'
                        : 'Keep a record of your friends so you can track what they borrow.',
                    buttonText: _searchQuery.isEmpty ? 'Add Friend' : null,
                    onButtonPressed: () => AddBorrowerDialog.show(context),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88, top: 4),
                    itemCount: borrowers.length,
                    itemBuilder: (ctx, index) {
                      final borrower = borrowers[index];
                      final nextLoan = _nextLoanForBorrower(
                        appState.activeLoans,
                        borrower.id,
                      );
                      final DueUrgency? avatarUrgency =
                          nextLoan?.getUrgency();

                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (ctx) => BorrowerDetailScreen(
                                  borrowerId: borrower.id!,
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                BorrowerAvatar(
                                  name: borrower.name,
                                  radius: 22,
                                  urgency: avatarUrgency,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        borrower.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                          color: AppTheme.textPrimary(context),
                                        ),
                                      ),
                                      if (borrower.phone != null &&
                                          borrower.phone!.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          borrower.phone!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textSecondary(context),
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Text(
                                            '${borrower.activeLoansCount} Out',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: borrower.activeLoansCount > 0
                                                  ? AppTheme.brandTeal(context)
                                                  : AppTheme.textSecondary(context),
                                            ),
                                          ),
                                          Text(
                                            ' · ${borrower.totalLoansCount} total',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: AppTheme.textSecondary(context),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (nextLoan != null)
                                  StatusBadge(
                                    urgency: nextLoan.getUrgency(),
                                    customLabel: _dueLabelForLoan(nextLoan),
                                  )
                                else if (borrower.totalLoansCount > 0)
                                  const StatusBadge(
                                    urgency: DueUrgency.returned,
                                    customLabel: 'All returned',
                                  )
                                else
                                  Icon(
                                    Icons.chevron_right,
                                    color: AppTheme.textSecondary(context),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => AddBorrowerDialog.show(context),
        child: const Icon(Icons.person_add_rounded),
      ),
    );
  }
}
