import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/negara.dart';
import '../../../widgets/app_sheet.dart';
import '../../../widgets/list_row.dart';
import '../../../widgets/search_field.dart';
import '../jelajah_provider.dart';

/// Bottom sheet untuk memilih negara (form admin). Mengembalikan null kalau ditutup.
Future<Negara?> showNegaraPicker(BuildContext context) {
  return showAppSheet<Negara>(
    context,
    builder: (_) => ChangeNotifierProvider.value(
      value: context.read<JelajahProvider>(),
      child: const _Picker(),
    ),
  );
}

class _Picker extends StatefulWidget {
  const _Picker();

  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final list = context.watch<JelajahProvider>().cari(_query, ikutBenua: false);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, scroll) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, 12),
              child: Text('Pilih negara', style: AppText.h2),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              child: SearchField(hint: 'Cari negara', onChanged: (q) => setState(() => _query = q)),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                controller: scroll,
                itemCount: list.length,
                itemBuilder: (context, i) => ListRow(
                  leading: list[i].kode,
                  title: list[i].nama,
                  subtitle: list[i].benua,
                  onTap: () => Navigator.pop(context, list[i]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
