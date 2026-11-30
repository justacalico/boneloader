import 'package:flutter/foundation.dart';

import '../models/modio_mod.dart';
import '../views/app_pages.dart';

class NavigationStore extends ChangeNotifier {
  AppPage _page = AppPage.browse;
  ModioMod? _openMod;

  AppPage get page => _page;
  ModioMod? get openMod => _openMod;

  void goTo(AppPage page) {
    _page = page;
    _openMod = null;
    notifyListeners();
  }

  void openModDetail(ModioMod mod) {
    _openMod = mod;
    notifyListeners();
  }

  void closeModDetail() {
    _openMod = null;
    notifyListeners();
  }
}
