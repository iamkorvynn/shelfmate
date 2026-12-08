import 'package:material_ui/material_ui.dart';
import '../../../models/category.dart';
import '../../../models/loan.dart';
import '../../../state/app_state.dart';
import '../../common/confirm_dialog.dart';
import '../../common/empty_state_view.dart';
import '../../common/shelf_app_bar.dart';
import '../../theme/app_theme.dart';
import 'lend_item_sheet.dart';
import 'mark_returned_dialog.dart';
import 'widgets/loan_card.dart';

enum _StatusFilter { all, out, dueSoon, overdue }

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key});

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  ItemCategory? _selectedCategory;
  _StatusFilter _statusFilter = _StatusFilter.all;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<Loan> _filterLoans(List<Loan> loans, {required bool isOutTab}) {
    return loans.where((loan) {
      if (_selectedCategory != null && loan.itemCategory != _selectedCategory) {
        return false;
      }
      if (isOutTab && _statusFilter != _StatusFilter.all) {
        if (_statusFilter == _StatusFilter.dueSoon && !loan.isDueSoon()) {
          return false;
        }
        if (_statusFilter == _StatusFilter.overdue && !loan.isOverdue()) {
          return false;
        }
        if (_statusFilter == _StatusFilter.out && !loan.isOut) {
          return false;
        }
      }
      if (_searchQuery.isNotEmpty) {
        final matchItem = loan.itemName.toLowerCase().contains(_searchQuery);
        final matchBorrower =
            loan.borrowerName.toLowerCase().contains(_searchQuery);
        final matchNotes =
            loan.notes?.toLowerCase().contains(_searchQuery) ?? false;
        if (!matchItem && !matchBorrower && !matchNotes) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  bool get _hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _selectedCategory != null ||
      _statusFilter != _StatusFilter.all;

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    final filteredActive = _filterLoans(appState.activeLoans, isOutTab: true);
    final filteredReturned =
        _filterLoans(appState.returnedLoans, isOutTab: false);
    final teal = AppTheme.brandTeal(context);

    return Scaffold(
      appBar: ShelfAppBar(
        title: 'ShelfMate',
        onSettingsTap: () => appState.setNavIndex(4),
        bottom: TabBar(
          controller: _tabController,
          labelColor: teal,
          unselectedLabelColor: AppTheme.textSecondary(context),
          indicatorColor: teal,
          indicatorWeight: 3,
          tabs: [
            Tab(
              text: 'Out (${appState.activeLoans.length})',
              icon: const Icon(Icons.outbox_rounded),
            ),
            Tab(
              text: 'Returned (${appState.returnedLoans.length})',
              icon: const Icon(Icons.assignment_turned_in_rounded),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search Bar (Stitch style)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search items or borrowers...',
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

          // Status Filter Chips Row (Stitch: All, Out, Due soon, Overdue, Returned)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _selectedCategory == null &&
                      _statusFilter == _StatusFilter.all &&
                      _tabController.index == 0,
                  selectedColor: teal,
                  checkmarkColor: Colors.white,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    color: _selectedCategory == null &&
                            _statusFilter == _StatusFilter.all &&
                            _tabController.index == 0
                        ? Colors.white
                        : AppTheme.textSecondary(context),
                    fontWeight: FontWeight.w600,
                  ),
                  shape: const StadiumBorder(),
                  onSelected: (_) {
                    setState(() {
                      _selectedCategory = null;
                      _statusFilter = _StatusFilter.all;
                      _tabController.animateTo(0);
                    });
                  },
                ),
                const SizedBox(width: 6),
                _buildStatusChip(
                  context: context,
                  label: 'Out',
                  selected: _statusFilter == _StatusFilter.out &&
                      _tabController.index == 0,
                  onSelected: () {
                    setState(() {
                      _statusFilter = _StatusFilter.out;
                      _tabController.animateTo(0);
                    });
                  },
                ),
                const SizedBox(width: 6),
                _buildStatusChip(
                  context: context,
                  label: 'Due soon',
                  selected: _statusFilter == _StatusFilter.dueSoon &&
                      _tabController.index == 0,
                  onSelected: () {
                    setState(() {
                      _statusFilter = _StatusFilter.dueSoon;
                      _tabController.animateTo(0);
                    });
                  },
                ),
                const SizedBox(width: 6),
                _buildStatusChip(
                  context: context,
                  label: 'Overdue',
                  selected: _statusFilter == _StatusFilter.overdue &&
                      _tabController.index == 0,
                  onSelected: () {
                    setState(() {
                      _statusFilter = _StatusFilter.overdue;
                      _tabController.animateTo(0);
                    });
                  },
                ),
                const SizedBox(width: 6),
                _buildStatusChip(
                  context: context,
                  label: 'Returned',
                  selected: _tabController.index == 1,
                  onSelected: () {
                    setState(() {
                      _statusFilter = _StatusFilter.all;
                      _tabController.animateTo(1);
                    });
                  },
                ),
              ],
            ),
          ),

          // Category Filter Chips Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: ItemCategory.values.map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: FilterChip(
                    avatar: Icon(
                      cat.icon,
                      size: 14,
                      color: isSelected ? Colors.white : cat.color,
                    ),
                    label: Text(cat.displayName),
                    selected: isSelected,
                    selectedColor: cat.color,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      color: isSelected
                          ? Colors.white
                          : AppTheme.textSecondary(context),
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                    shape: const StadiumBorder(),
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = selected ? cat : null;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 4),

          // Tab Bar Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildActiveTab(context, appState, filteredActive),
                _buildReturnedTab(context, appState, filteredReturned),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => LendItemSheet.show(context),
        icon: const Icon(Icons.add),
        label: const Text('Lend Item'),
      ),
    );
  }

  Widget _buildStatusChip({
    required BuildContext context,
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    final teal = AppTheme.brandTeal(context);
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: teal,
      backgroundColor: AppTheme.cardBackground(context),
      side: BorderSide(
        color: selected ? teal : AppTheme.cardBorder(context),
      ),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: selected ? Colors.white : AppTheme.textSecondary(context),
      ),
      shape: const StadiumBorder(),
      onSelected: (_) => onSelected(),
    );
  }

  Widget _buildListHeader(BuildContext context, String title, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSecondary(context),
            ),
          ),
          Text(
            '$count ${count == 1 ? 'item' : 'items'}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTheme.textSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveTab(
    BuildContext context,
    AppState appState,
    List<Loan> loans,
  ) {
    if (loans.isEmpty) {
      return EmptyStateView(
        icon: Icons.inventory_2_outlined,
        title: _hasActiveFilters ? 'No matching items' : 'No items currently out',
        message: _hasActiveFilters
            ? 'Try adjusting your search or filter.'
            : 'Everything you own is in your possession.\nLend an item to start tracking!',
        buttonText: !_hasActiveFilters ? 'Lend Item' : null,
        onButtonPressed: () => LendItemSheet.show(context),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 92, top: 4),
      itemCount: loans.length + 1,
      itemBuilder: (ctx, index) {
        if (index == 0) {
          return _buildListHeader(context, 'Lent Items', loans.length);
        }
        final loan = loans[index - 1];
        return LoanCard(
          loan: loan,
          onReturn: () async {
            final returnDate = await MarkReturnedDialog.show(context, loan);
            if (returnDate != null) {
              await appState.markReturned(loan.id!, returnDate);
            }
          },
          onDelete: () async {
            final confirm = await ConfirmDialog.show(
              context: context,
              title: 'Delete Loan',
              message:
                  'Are you sure you want to delete this loan record for "${loan.itemName}"?',
              isDestructive: true,
            );
            if (confirm) {
              await appState.deleteLoan(loan.id!);
            }
          },
        );
      },
    );
  }

  Widget _buildReturnedTab(
    BuildContext context,
    AppState appState,
    List<Loan> loans,
  ) {
    if (loans.isEmpty) {
      return EmptyStateView(
        icon: Icons.history_rounded,
        title: _hasActiveFilters ? 'No matching history' : 'No returned items yet',
        message: _hasActiveFilters
            ? 'Try adjusting your search or category filter.'
            : 'Items returned by friends will appear here with loan duration and dates.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 92, top: 4),
      itemCount: loans.length + 1,
      itemBuilder: (ctx, index) {
        if (index == 0) {
          return _buildListHeader(context, 'Returned Items', loans.length);
        }
        final loan = loans[index - 1];
        return LoanCard(
          loan: loan,
          onLendAgain: () {
            LendItemSheet.show(
              context,
              initialItemName: loan.itemName,
              initialCategory: loan.itemCategory,
            );
          },
          onDelete: () async {
            final confirm = await ConfirmDialog.show(
              context: context,
              title: 'Delete Record',
              message:
                  'Are you sure you want to delete this history record for "${loan.itemName}"?',
              isDestructive: true,
            );
            if (confirm) {
              await appState.deleteLoan(loan.id!);
            }
          },
        );
      },
    );
  }
}
