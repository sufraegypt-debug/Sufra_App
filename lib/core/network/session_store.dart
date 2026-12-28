import 'package:shared_preferences/shared_preferences.dart';

/// Guest cart session id persistence (§3.10, §7.4).
abstract class SessionStore {
  String? readSync();
  Future<void> write(String sessionId);
  Future<void> clear();
}

class PrefsSessionStore implements SessionStore {
  PrefsSessionStore({this.prefs});

  SharedPreferences? prefs;
  String? _cached;
  static const _key = 'sufra_cart_session_id';

  Future<void> init() async {
    final p = await _ensurePrefs();
    _cached = p.getString(_key);
  }

  @override
  String? readSync() => _cached;

  @override
  Future<void> write(String sessionId) async {
    _cached = sessionId;
    await (await _ensurePrefs()).setString(_key, sessionId);
  }

  @override
  Future<void> clear() async {
    _cached = null;
    await (await _ensurePrefs()).remove(_key);
  }

  Future<SharedPreferences> _ensurePrefs() async =>
      prefs ??= await SharedPreferences.getInstance();
}

class InMemorySessionStore implements SessionStore {
  String? _sessionId;

  @override
  String? readSync() => _sessionId;

  @override
  Future<void> write(String sessionId) async => _sessionId = sessionId;

  @override
  Future<void> clear() async => _sessionId = null;
}
