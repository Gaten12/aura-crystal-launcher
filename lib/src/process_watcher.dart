import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// Polls the Windows process list so the launcher can show whether
/// a game or a trainer is running.
class ProcessWatcher extends ChangeNotifier {
  Set<String> _names = {};
  Timer? _timer;
  bool _busy = false;

  bool isRunning(String exeName) =>
      exeName.isNotEmpty && _names.contains(exeName.toLowerCase());

  void startWatching({Duration every = const Duration(seconds: 3)}) {
    if (!Platform.isWindows || _timer != null) return;
    _poll();
    _timer = Timer.periodic(every, (_) => _poll());
  }

  Future<void> _poll() async {
    if (_busy) return;
    _busy = true;
    try {
      final r = await Process.run('tasklist', ['/FO', 'CSV', '/NH']);
      final next = <String>{};
      for (final line in r.stdout.toString().split('\n')) {
        final m = RegExp(r'^"([^"]+)"').firstMatch(line.trim());
        if (m != null) next.add(m.group(1)!.toLowerCase());
      }
      if (!setEquals(next, _names)) {
        _names = next;
        notifyListeners();
      }
    } catch (_) {
      // Keep the last known list.
    } finally {
      _busy = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
