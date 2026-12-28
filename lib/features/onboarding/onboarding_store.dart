import 'package:shared_preferences/shared_preferences.dart';

/// First-launch gate (task 7 §2). The key is versioned so a future rewrite of
/// the slides can deliberately re-show onboarding. Per-install only (D7d).
abstract class OnboardingStore {
  bool get seen;
  Future<void> markSeen();
}

class PrefsOnboardingStore implements OnboardingStore {
  PrefsOnboardingStore({this.prefs});

  static const String key = 'onboarding_seen_v1';

  SharedPreferences? prefs;
  bool _seen = false;

  Future<void> init() async {
    final p = await _ensurePrefs();
    _seen = p.getBool(key) ?? false;
  }

  @override
  bool get seen => _seen;

  @override
  Future<void> markSeen() async {
    _seen = true;
    await (await _ensurePrefs()).setBool(key, true);
  }

  Future<SharedPreferences> _ensurePrefs() async =>
      prefs ??= await SharedPreferences.getInstance();
}

class InMemoryOnboardingStore implements OnboardingStore {
  @override
  bool seen = false;

  @override
  Future<void> markSeen() async => seen = true;
}

/// Shared mutable gate read by the router's redirect on each navigation.
class OnboardingGate {
  OnboardingGate(this.seen);

  bool seen;
}
