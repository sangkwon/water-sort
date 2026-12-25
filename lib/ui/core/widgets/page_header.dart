import 'package:material_ui/material_ui.dart';
import 'package:watersort/ui/core/wide_screen.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';

/// Back button and centered title at the top of a page opened from home.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 16 + WideScreen.margin(context),
        vertical: 8,
      ),
      child: Row(
        children: [
          GestureDetector(
            key: const Key('page_back_button'),
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: AppColors.headingWhite,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppColors.font,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.headingWhite,
              ),
            ),
          ),
          // Balances the back button so the title stays centered.
          const SizedBox(width: 50),
        ],
      ),
    );
  }
}
