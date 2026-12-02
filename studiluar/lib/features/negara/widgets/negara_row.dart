import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/gambar.dart';
import '../../../core/router/routes.dart';
import '../../../data/models/negara.dart';
import '../../../widgets/list_row.dart';
import '../../../widgets/skeleton.dart';
import '../jelajah_provider.dart';

/// Baris negara dengan jumlah kampus; membuka Detail negara.
class NegaraRow extends StatelessWidget {
  const NegaraRow(this.negara, {super.key});

  final Negara negara;

  @override
  Widget build(BuildContext context) {
    final label = context.select<JelajahProvider, String>((j) => j.labelJumlahKampus(negara.kode));
    return ListRow(
      leading: negara.kode,
      leadingGambar: Gambar.bendera(negara.kode),
      leadingPenuh: true,
      leadingHeroTag: Gambar.heroBendera(negara.kode),
      title: negara.nama,
      subtitle: label.isEmpty ? null : label,
      subtitleWidget: label.isEmpty
          ? const Padding(
              padding: EdgeInsets.only(top: 4),
              child: SkeletonBox(width: 72, height: 12),
            )
          : null,
      onTap: () => context.push(Routes.detailNegara(negara.kode)),
    );
  }
}
