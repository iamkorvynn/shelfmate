import 'package:material_ui/material_ui.dart';
import 'package:shelfmate/models/loan_status.dart';
import 'package:shelfmate/services/date_formatter.dart';
import 'package:shelfmate/state/app_state.dart';
import 'package:shelfmate/ui/common/confirm_dialog.dart';
import 'package:shelfmate/ui/theme/app_theme.dart';
import 'widgets/data_dialogs.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    final settings = appState.settings;
    final teal = AppTheme.brandTeal(context);
    final tealBg = AppTheme.brandTealContainer(context);
    final dangerColors = AppTheme.urgencyColors(context, DueUrgency.overdue);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Loan & Reminder Preferences Section
            _buildSectionHeader(context, 'LOAN PREFERENCES'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: _LeadingIconBadge(
                      icon: Icons.date_range_rounded,
                      bgColor: tealBg,
                      fgColor: teal,
                    ),
                    title: Text(
                      'Default Loan Period',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                    subtitle: Text(
                      '${settings.defaultLoanPeriodDays} days',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: teal,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Slider(
                          value: settings.defaultLoanPeriodDays
                              .toDouble()
                              .clamp(1.0, 90.0),
                          min: 1,
                          max: 90,
                          divisions: 89,
                          label: '${settings.defaultLoanPeriodDays} days',
                          activeColor: teal,
                          onChanged: (val) {
                            appState.updateSettings(
                              settings.copyWith(defaultLoanPeriodDays: val.round()),
                            );
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [7, 14, 30].map((days) {
                              final selected =
                                  settings.defaultLoanPeriodDays == days;
                              return ChoiceChip(
                                label: Text('$days days'),
                                selected: selected,
                                selectedColor: tealBg,
                                backgroundColor: AppTheme.subtleFill(context),
                                labelStyle: TextStyle(
                                  fontSize: 12,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: selected
                                      ? teal
                                      : AppTheme.textSecondary(context),
                                ),
                                shape: const StadiumBorder(),
                                side: BorderSide.none,
                                onSelected: (_) {
                                  appState.updateSettings(
                                    settings.copyWith(defaultLoanPeriodDays: days),
                                  );
                                },
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: _LeadingIconBadge(
                      icon: Icons.alarm_rounded,
                      bgColor: tealBg,
                      fgColor: teal,
                    ),
                    title: Text(
                      'Daily Reminder Time',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                    subtitle: Text(
                      DateFormatter.formatTime(
                        settings.reminderTime,
                        use24Hour: settings.use24HourClock,
                      ),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: teal,
                      ),
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: AppTheme.textSecondary(context),
                    ),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: settings.reminderTime,
                      );
                      if (picked != null) {
                        await appState.updateSettings(
                          settings.copyWith(
                            reminderHour: picked.hour,
                            reminderMinute: picked.minute,
                          ),
                        );
                      }
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: _LeadingIconBadge(
                      icon: Icons.schedule_rounded,
                      bgColor: tealBg,
                      fgColor: teal,
                    ),
                    title: Text(
                      '24-Hour Clock',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                    subtitle: Text(
                      settings.use24HourClock
                          ? '24-hour format'
                          : '12-hour AM/PM format',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                    value: settings.use24HourClock,
                    activeThumbColor: Colors.white,
                    activeTrackColor: teal,
                    onChanged: (val) {
                      appState.updateSettings(
                        settings.copyWith(use24HourClock: val),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Data Management Section
            _buildSectionHeader(context, 'DATA & BACKUP'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: _LeadingIconBadge(
                      icon: Icons.table_chart_rounded,
                      bgColor: tealBg,
                      fgColor: teal,
                    ),
                    title: Text(
                      'Export Data (CSV)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                    subtitle: Text(
                      'Export all loan history to CSV format',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: AppTheme.textSecondary(context),
                    ),
                    onTap: () async {
                      final csv = await appState.exportCsv();
                      if (context.mounted) {
                        CsvExportDialog.show(context, csv);
                      }
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: _LeadingIconBadge(
                      icon: Icons.cloud_download_rounded,
                      bgColor: tealBg,
                      fgColor: teal,
                    ),
                    title: Text(
                      'Backup Data (JSON)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                    subtitle: Text(
                      'Generate a complete database backup',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: AppTheme.textSecondary(context),
                    ),
                    onTap: () async {
                      final json = await appState.exportBackupJson();
                      if (context.mounted) {
                        JsonBackupDialog.show(context, json);
                      }
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: _LeadingIconBadge(
                      icon: Icons.cloud_upload_rounded,
                      bgColor: tealBg,
                      fgColor: teal,
                    ),
                    title: Text(
                      'Restore Data (JSON)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                    subtitle: Text(
                      'Import and restore from a JSON backup',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: AppTheme.textSecondary(context),
                    ),
                    onTap: () {
                      JsonRestoreDialog.show(context);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Danger Zone Section (Stitch layout)
            _buildSectionHeader(context, 'DANGER ZONE', color: dangerColors.fg),
            Card(
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                leading: _LeadingIconBadge(
                  icon: Icons.warning_amber_rounded,
                  bgColor: dangerColors.bg,
                  fgColor: dangerColors.fg,
                ),
                title: Text(
                  'Clear All Data',
                  style: TextStyle(
                    color: dangerColors.fg,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  'Permanently delete all items, borrowers, and loans',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary(context),
                  ),
                ),
                trailing: Icon(Icons.chevron_right, color: dangerColors.fg),
                onTap: () async {
                  final confirm = await ConfirmDialog.show(
                    context: context,
                    title: 'Clear All Data?',
                    message:
                        'This will permanently delete all friends, items, loans, and reset settings. The app will return to an empty state.\n\nThis cannot be undone.',
                    confirmText: 'Delete Everything',
                    isDestructive: true,
                  );
                  if (confirm) {
                    await appState.clearAllData();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('All data cleared successfully.'),
                          backgroundColor: dangerColors.fg,
                        ),
                      );
                    }
                  }
                },
              ),
            ),

            const SizedBox(height: 10),

            // About Section
            _buildSectionHeader(context, 'ABOUT SHELFMATE'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _LeadingIconBadge(
                          icon: Icons.shelves,
                          bgColor: tealBg,
                          fgColor: teal,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ShelfMate',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary(context),
                              ),
                            ),
                            Text(
                              'Personal Lending Tracker',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '"What did I lend, to whom, and when is it coming back?"',
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        fontSize: 13,
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '100% offline & local. No accounts, no cloud, no analytics.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title, {
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: color ?? AppTheme.textSecondary(context),
        ),
      ),
    );
  }
}

class _LeadingIconBadge extends StatelessWidget {
  final IconData icon;
  final Color bgColor;
  final Color fgColor;

  const _LeadingIconBadge({
    required this.icon,
    required this.bgColor,
    required this.fgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: fgColor, size: 20),
    );
  }
}
