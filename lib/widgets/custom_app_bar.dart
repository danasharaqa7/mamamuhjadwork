import 'package:flutter/material.dart';
import 'package:muhjaaa/utils/app_colors.dart';

// ويدجت الـ AppBar المخصص والقابل لإعادة الاستخدام
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.centerTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    final appBarTheme = Theme.of(context).appBarTheme;
    final canPop = Navigator.canPop(context);

    return AppBar(
      backgroundColor: appBarTheme.backgroundColor,
      elevation: appBarTheme.elevation,
      iconTheme: appBarTheme.iconTheme,
      title: Text(title, style: appBarTheme.titleTextStyle),
      centerTitle: centerTitle,

      // ✅ --- تم تعديل هذا الجزء --- ✅
      // إضافة زر رجوع تلقائي إذا لم يتم توفير زر `leading` وكانت الصفحة قابلة للرجوع
      leading:
          leading ??
          (canPop
              ? IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios,
                    color: AppColors.primaryRed,
                  ),
                  onPressed: () => Navigator.pop(context),
                )
              : null),

      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
