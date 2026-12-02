import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../data/models/incaran.dart';
import 'app_badge.dart';

/// Badge status incaran. Riset & ditolak netral, berkas biru, daftar & diterima hijau.
/// Tidak pernah amber (amber khusus waktu).
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});

  final StatusIncaran status;

  static BadgeTone tone(StatusIncaran s) => switch (s) {
    StatusIncaran.riset || StatusIncaran.ditolak => BadgeTone.neutral,
    StatusIncaran.berkas => BadgeTone.primary,
    StatusIncaran.daftar || StatusIncaran.diterima => BadgeTone.success,
  };

  @override
  Widget build(BuildContext context) => AppBadge(status.label, tone: tone(status));
}

/// Bar progres 4 segmen di kartu incaran.
class ProgresSegmen extends StatelessWidget {
  const ProgresSegmen(this.status, {super.key});

  final StatusIncaran status;

  @override
  Widget build(BuildContext context) {
    final warna = switch (status) {
      StatusIncaran.diterima => AppColors.success,
      StatusIncaran.ditolak => AppColors.inkMuted,
      _ => AppColors.primary,
    };
    return Row(
      children: [
        for (var i = 0; i < 4; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: i < status.langkah ? warna : AppColors.neutralTint,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
