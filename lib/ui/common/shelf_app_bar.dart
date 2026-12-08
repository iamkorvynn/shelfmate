import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Top AppBar matching the Stitch ShelfMate header:
/// shelf icon badge, bold brand/screen title, and optional settings action.
class ShelfAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onSettingsTap;
  final PreferredSizeWidget? bottom;
  final List<Widget>? actions;

  const ShelfAppBar({
    super.key,
    this.title = 'ShelfMate',
    this.onSettingsTap,
    this.bottom,
    this.actions,
  });

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final teal = AppTheme.brandTeal(context);
    final tealBg = AppTheme.brandTealContainer(context);

    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 16,
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: tealBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.shelves, color: teal, size: 20),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: title == 'ShelfMate' ? teal : AppTheme.textPrimary(context),
              ),
            ),
          ),
        ],
      ),
      actions: [
        ...?actions,
        if (onSettingsTap != null)
          IconButton(
            icon: Icon(
              Icons.settings_outlined,
              color: AppTheme.textSecondary(context),
            ),
            tooltip: 'Settings',
            onPressed: onSettingsTap,
          ),
        const SizedBox(width: 4),
      ],
      bottom: bottom,
    );
  }
}
