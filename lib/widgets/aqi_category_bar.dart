import 'package:material_ui/material_ui.dart';

import '../models/air_quality_model.dart';
import '../screens/category_stations_screen.dart';

/// Deretan tombol kategori AQI (Baik ... Berbahaya).
/// Saat ditekan membuka daftar lokasi dengan kategori tersebut.
class AqiCategoryBar extends StatelessWidget {
  const AqiCategoryBar({super.key});

  static void open(BuildContext context, AqiCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CategoryStationsScreen(initialCategory: category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          for (final c in AqiCategory.values)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Material(
                color: c.color,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => open(context, c),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          c.label,
                          style: TextStyle(
                            color: c.onColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          c.range,
                          style: TextStyle(color: c.onColor, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
