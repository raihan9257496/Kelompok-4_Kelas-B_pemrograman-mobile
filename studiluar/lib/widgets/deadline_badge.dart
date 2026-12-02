import 'package:material_ui/material_ui.dart';

import '../core/extensions/format_ext.dart';
import 'app_badge.dart';

/// Badge sisa waktu. Amber hanya kalau ≤ 30 hari; lebih lama netral; lewat = "Ditutup".
class DeadlineBadge extends StatelessWidget {
  const DeadlineBadge({
    super.key,
    required this.deadline,
    this.singkat = false,
    this.diAtasGradient = false,
  });

  final DateTime deadline;

  /// "137 hari" alih-alih "137 hari lagi".
  final bool singkat;
  final bool diAtasGradient;

  static String label(DateTime deadline, {bool singkat = false}) {
    if (deadline.isBefore(DateTime.now())) return 'Ditutup';
    final d = deadline.sisaHari();
    if (d <= 0) return 'Hari ini';
    if (d == 1) return 'Besok';
    return singkat ? '$d hari' : '$d hari lagi';
  }

  @override
  Widget build(BuildContext context) {
    final ditutup = deadline.isBefore(DateTime.now());
    final mendesak = !ditutup && deadline.sisaHari() <= 30;
    final tone = !mendesak
        ? BadgeTone.neutral
        : (diAtasGradient ? BadgeTone.amberSolid : BadgeTone.amber);
    return AppBadge(label(deadline, singkat: singkat), tone: tone);
  }
}
