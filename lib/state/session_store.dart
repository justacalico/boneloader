import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/modio_user.dart';
import '../services/modio_api.dart';

class SessionStore extends ChangeNotifier {
  SessionStore(this._api, this._prefs);

  static const _tokenKey = 'modio.access_token';
  static const _userKey = 'modio.user';

  final ModioApi _api;
  final SharedPreferences _prefs;

  ModioUser? _user;
  bool _busy = false;
  Object? _error;

  ModioUser? get user => _user;
  bool get isSignedIn => _user != null;
  bool get busy => _busy;
  Object? get error => _error;

  Future<void> restore() async {
    final token = _prefs.getString(_tokenKey);
    if (token == null || token.isEmpty) return;
    _api.client.accessToken = token;
    final raw = _prefs.getString(_userKey);
    if (raw != null) {
      try {
        _user = ModioUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } on FormatException {
        _user = null;
      }
    }
    notifyListeners();
    try {
      _user = await _api.getMe();
      await _prefs.setString(_userKey, jsonEncode(_user!.toJson()));
    } catch (_) {
      _api.client.accessToken = null;
      _user = null;
      await _prefs.remove(_tokenKey);
      await _prefs.remove(_userKey);
    }
    notifyListeners();
  }

  Future<void> requestCode(String email) =>
      _run(() => _api.requestEmailCode(email));

  Future<bool> verifyCode(String code) => _run(() async {
        final res = await _api.exchangeEmailCode(code);
        await _finishSignIn(res.accessToken);
        return true;
      });

  Future<bool> signInWithToken(String token) => _run(() async {
        await _finishSignIn(token.trim());
        return true;
      });

  Future<void> _finishSignIn(String token) async {
    _api.client.accessToken = token;
    try {
      final me = await _api.getMe();
      _user = me;
      await _prefs.setString(_tokenKey, token);
      await _prefs.setString(_userKey, jsonEncode(me.toJson()));
    } catch (_) {
      _api.client.accessToken = null;
      rethrow;
    }
  }

  Future<void> signOut() async {
    _api.client.accessToken = null;
    _user = null;
    _error = null;
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_userKey);
    notifyListeners();
  }

  Future<T> _run<T>(Future<T> Function() work) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      return await work();
    } catch (e) {
      _error = e;
      rethrow;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
