import 'package:flutter/foundation.dart';

import '../models/modio_mod.dart';
import '../services/modio_api.dart';
import 'session_store.dart';

class SubscriptionsStore extends ChangeNotifier {
  SubscriptionsStore(this._api, this._session, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final ModioApi _api;
  final SessionStore _session;
  final DateTime Function() _now;

  List<ModioMod> _subs = [];
  bool _loading = false;
  Object? _error;
  DateTime? _lastSynced;

  List<ModioMod> get subs => _subs;
  bool get loading => _loading;
  Object? get error => _error;
  DateTime? get lastSynced => _lastSynced;

  bool isSubscribed(int modId) => _subs.any((m) => m.id == modId);

  Future<void> refresh() async {
    if (!_session.isSignedIn) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _subs = await _api.getAllSubscriptions();
      _lastSynced = _now();
    } catch (e) {
      _error = e;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> subscribe(ModioMod mod) async {
    await _api.subscribe(mod.id);
    if (!isSubscribed(mod.id)) {
      _subs = [..._subs, mod];
      notifyListeners();
    }
  }

  Future<void> unsubscribe(int modId) async {
    await _api.unsubscribe(modId);
    _subs = _subs.where((m) => m.id != modId).toList();
    notifyListeners();
  }

  void clear() {
    _subs = [];
    _error = null;
    _lastSynced = null;
    notifyListeners();
  }
}
