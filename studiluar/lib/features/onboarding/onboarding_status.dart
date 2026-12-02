import 'package:material_ui/material_ui.dart';

import '../../core/prefs/app_prefs.dart';

/// Apakah onboarding sudah dilihat. Dipakai router sebagai sinyal redirect.
class OnboardingStatus extends ValueNotifier<bool> {
  OnboardingStatus(this._prefs) : super(_prefs.onboardingSelesai);

  final AppPrefs _prefs;

  Future<void> selesaikan() async {
    await _prefs.tandaiOnboardingSelesai();
    value = true;
  }
}
