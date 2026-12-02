import 'package:material_ui/material_ui.dart';

import '../core/theme/app_icons.dart';
import '../core/theme/app_text.dart';
import 'circle_icon_button.dart';

/// Bar atas layar detail: tombol kembali bulat putih + judul H3,
/// atau widget lain (misalnya kolom cari) lewat [titleWidget].
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({super.key, this.title, this.titleWidget, this.onBack})
    : assert(title != null || titleWidget != null);

  final String? title;
  final Widget? titleWidget;
  final VoidCallback? onBack;

  @override
  Size get preferredSize => Size.fromHeight(titleWidget == null ? 56 : 68);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 20, 8),
        child: Row(
          children: [
            CircleIconButton(
              icon: AppIcons.arrowLeft,
              tooltip: 'Kembali',
              size: 40,
              tone: CircleIconTone.surface,
              onPressed: onBack ?? () => Navigator.maybePop(context),
            ),
            const SizedBox(width: 12),
            Expanded(
              child:
                  titleWidget ?? Text(title!, style: AppText.h3, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}
