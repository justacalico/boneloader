import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/modio_mod.dart';
import '../services/mod_installer.dart';
import 'library_store.dart';

enum TaskState { queued, downloading, extracting, done, failed }

class DownloadTask {
  DownloadTask(this.mod);

  final ModioMod mod;
  TaskState state = TaskState.queued;
  int received = 0;
  int total = 0;
  Object? error;
  String? installedPath;

  double get progress => total > 0 ? received / total : 0;
}

class DownloadsStore extends ChangeNotifier {
  DownloadsStore(this._installer, this._library);

  final ModInstaller _installer;
  final LibraryStore _library;

  final List<DownloadTask> _tasks = [];
  bool _running = false;

  List<DownloadTask> get tasks => UnmodifiableListView(_tasks);
  int get activeCount => _tasks
      .where(
        (t) =>
            t.state == TaskState.queued ||
            t.state == TaskState.downloading ||
            t.state == TaskState.extracting,
      )
      .length;

  void enqueue(ModioMod mod) {
    if (_tasks.any(
      (t) =>
          t.mod.id == mod.id &&
          t.state != TaskState.done &&
          t.state != TaskState.failed,
    )) {
      return;
    }
    _tasks.add(DownloadTask(mod));
    notifyListeners();
    _pump();
  }

  void enqueueAll(Iterable<ModioMod> mods) {
    for (final m in mods) {
      enqueue(m);
    }
  }

  Future<void> _pump() async {
    if (_running) return;
    _running = true;
    try {
      while (true) {
        final task = _tasks.cast<DownloadTask?>().firstWhere(
          (t) => t!.state == TaskState.queued,
          orElse: () => null,
        );
        if (task == null) break;
        task.state = TaskState.downloading;
        notifyListeners();
        try {
          task.installedPath = await _installer.install(
            task.mod,
            _library.modsDir,
            onProgress: (r, t) {
              task.received = r;
              task.total = t;
              notifyListeners();
            },
            onExtracting: () {
              task.state = TaskState.extracting;
              notifyListeners();
            },
          );
          task.state = TaskState.done;
        } catch (e) {
          task.state = TaskState.failed;
          task.error = e;
        }
        notifyListeners();
        await _library.rescan();
      }
    } finally {
      _running = false;
    }
  }

  void clearFinished() {
    _tasks.removeWhere(
      (t) => t.state == TaskState.done || t.state == TaskState.failed,
    );
    notifyListeners();
  }
}
