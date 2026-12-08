import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shelfmate/state/app_state.dart';
import 'package:shelfmate/ui/common/borrower_avatar.dart';
import 'package:shelfmate/ui/common/confirm_dialog.dart';
import 'package:shelfmate/ui/screens/items/lend_item_sheet.dart';
import 'package:shelfmate/ui/screens/items/mark_returned_dialog.dart';
import 'package:shelfmate/ui/screens/items/widgets/loan_card.dart';
import 'package:shelfmate/ui/theme/app_theme.dart';
import 'widgets/add_borrower_dialog.dart';

class BorrowerDetailScreen extends StatelessWidget {
  final int borrowerId;

  const BorrowerDetailScreen({super.key, required this.borrowerId});

  Future<void> _handleContactAction(
    BuildContext context, {
    required String actionLabel,
    String? phone,
  }) async {
    if (phone == null || phone.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No phone number saved for $actionLabel.')),
      );
      return;
    }
    await Clipboard.setData(ClipboardData(text: phone.trim()));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Copied ${phone.trim()} for $actionLabel')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    final borrowers =
        appState.borrowers.where((b) => b.id == borrowerId).toList();

    if (borrowers.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Friend Details')),
        body: const Center(child: Text('Friend not found')),
      );
    }

    final borrower = borrowers.first;
    final activeLoans =
        appState.activeLoans.where((l) => l.borrowerId == borrower.id).toList();
    final returnedLoans = appState.returnedLoans
        .where((l) => l.borrowerId == borrower.id)
        .toList();
    final teal = AppTheme.brandTeal(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(borrower.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Friend',
            onPressed: () =>
                AddBorrowerDialog.show(context, existingBorrower: borrower),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete Friend',
            onPressed: () async {
              final confirm = await ConfirmDialog.show(
                context: context,
                title: 'Delete Friend',
                message:
                    'Are you sure you want to delete ${borrower.name}? Any loans associated with this friend will also be deleted.',
                isDestructive: true,
              );
              if (confirm) {
                await appState.deleteBorrower(borrower.id!);
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 92),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stitch Borrower Header Card
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.cardBackground(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.cardBorder(context)),
              ),
              child: Column(
                children: [
                  BorrowerAvatar(name: borrower.name, radius: 34),
                  const SizedBox(height: 12),
                  Text(
                    borrower.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${activeLoans.length} Out Now · ${returnedLoans.length} returned',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textSecondary(context),
                    ),
                  ),
                  if (borrower.phone != null && borrower.phone!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      borrower.phone!,
                      style: TextStyle(
                        fontSize: 13,
                        color: teal,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _ContactActionButton(
                          icon: Icons.call_outlined,
                          label: 'Call',
                          onTap: () => _handleContactAction(
                            context,
                            actionLabel: 'Call',
                            phone: borrower.phone,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ContactActionButton(
                          icon: Icons.chat_bubble_outline_rounded,
                          label: 'Message',
                          onTap: () => _handleContactAction(
                            context,
                            actionLabel: 'Message',
                            phone: borrower.phone,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ContactActionButton(
                          icon: Icons.edit_outlined,
                          label: 'Edit',
                          onTap: () => AddBorrowerDialog.show(
                            context,
                            existingBorrower: borrower,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Currently Out Section
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Row(
                children: [
                  Text(
                    'Currently Borrowed (${activeLoans.length})',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary(context),
                    ),
                  ),
                ],
              ),
            ),

            if (activeLoans.isEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardBackground(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.cardBorder(context)),
                ),
                child: Center(
                  child: Text(
                    'No items currently borrowed by ${borrower.name}.',
                    style: TextStyle(
                      color: AppTheme.textSecondary(context),
                      fontSize: 13,
                    ),
                  ),
                ),
              )
            else
              ...activeLoans.map((loan) {
                return LoanCard(
                  loan: loan,
                  onReturn: () async {
                    final returnDate = await MarkReturnedDialog.show(context, loan);
                    if (returnDate != null) {
                      await appState.markReturned(loan.id!, returnDate);
                    }
                  },
                );
              }),

            const SizedBox(height: 12),

            // Borrowing History Section
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              child: Text(
                'Borrowing History (${returnedLoans.length})',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary(context),
                ),
              ),
            ),

            if (returnedLoans.isEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardBackground(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.cardBorder(context)),
                ),
                child: Center(
                  child: Text(
                    'No past returned loans for ${borrower.name}.',
                    style: TextStyle(
                      color: AppTheme.textSecondary(context),
                      fontSize: 13,
                    ),
                  ),
                ),
              )
            else
              ...returnedLoans.map((loan) {
                return LoanCard(
                  loan: loan,
                  onLendAgain: () {
                    LendItemSheet.show(
                      context,
                      preselectedBorrower: borrower,
                      initialItemName: loan.itemName,
                      initialCategory: loan.itemCategory,
                    );
                  },
                );
              }),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          LendItemSheet.show(
            context,
            preselectedBorrower: borrower,
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Lend to Friend'),
      ),
    );
  }
}

class _ContactActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ContactActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final teal = AppTheme.brandTeal(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: AppTheme.subtleFill(context),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: teal),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
