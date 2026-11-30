import 'dart:io';
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart';
import 'package:window_manager/window_manager.dart';

abstract class WindowController {
  Future<void> close();
  Future<void> minimize();
  Future<void> maximize();
  Future<void> restore();
  Future<bool> isMaximized();
  Future<void> startDragging();
}

class WindowManagerController implements WindowController {
  const WindowManagerController();

  @override
  Future<void> close() => windowManager.close();
  @override
  Future<void> minimize() => windowManager.minimize();
  @override
  Future<void> maximize() => windowManager.maximize();
  @override
  Future<void> restore() => windowManager.unmaximize();
  @override
  Future<bool> isMaximized() => windowManager.isMaximized();
  @override
  Future<void> startDragging() => windowManager.startDragging();
}

class NullWindowController implements WindowController {
  const NullWindowController();
  @override
  Future<void> close() async {}
  @override
  Future<void> minimize() async {}
  @override
  Future<void> maximize() async {}
  @override
  Future<void> restore() async {}
  @override
  Future<bool> isMaximized() async => false;
  @override
  Future<void> startDragging() async {}
}

WindowController defaultWindowController() =>
    kIsWeb || !(Platform.isLinux || Platform.isWindows || Platform.isMacOS)
        ? const NullWindowController()
        : const WindowManagerController();

Future<void> initDesktopWindow() async {
  try {
    await windowManager.ensureInitialized();
    const options = WindowOptions(
      size: Size(1280, 800),
      minimumSize: Size(960, 600),
      center: true,
      titleBarStyle: TitleBarStyle.hidden,
      windowButtonVisibility: false,
      title: 'Boneloader',
    );
    // coverage:ignore-start
    await windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.show();
      await windowManager.focus();
    });
    // coverage:ignore-end
  } catch (_) {
    // No window manager binding (tests, embedded): run without custom chrome.
  }
}
