import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/gambar.dart';
import '../../../core/extensions/string_ext.dart';
import '../../../core/router/routes.dart';
import '../../../data/models/kampus.dart';
import '../../../widgets/list_row.dart';

/// Baris kampus (inisial, nama, domain atau negara); membuka Detail kampus.
class KampusRow extends StatelessWidget {
  const KampusRow(this.kampus, {super.key, this.subtitle});

  final Kampus kampus;

  /// Default domain kampus. Di hasil cari diisi nama negara.
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return ListRow(
      leading: kampus.nama.initials,
      leadingGambar: Gambar.logoKampus(kampus.id),
      title: kampus.nama,
      subtitle: subtitle ?? kampus.domain,
      onTap: () => context.push(Routes.detailKampus(kampus.kodeNegara, kampus.id)),
    );
  }
}
