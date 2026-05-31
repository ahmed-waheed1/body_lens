import 'package:body_lens/core/providers/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kOnboardingDone = 'onboarding_done';

final onboardingDoneProvider = Provider<bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getBool(_kOnboardingDone) ?? false;
});

Future<void> completeOnboarding(SharedPreferences prefs) =>
    prefs.setBool(_kOnboardingDone, true);
