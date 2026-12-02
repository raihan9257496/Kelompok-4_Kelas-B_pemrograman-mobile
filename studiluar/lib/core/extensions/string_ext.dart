extension StringX on String {
  /// "Muhammad Irgi" → "MI", "Irgi" → "IR".
  String get initials {
    final words = trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) {
      final w = words.first;
      return (w.length >= 2 ? w.substring(0, 2) : w).toUpperCase();
    }
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  /// Kata pertama, untuk sapaan "Halo, Irgi".
  String get firstWord {
    final t = trim();
    final i = t.indexOf(RegExp(r'\s'));
    return i == -1 ? t : t.substring(0, i);
  }
}
