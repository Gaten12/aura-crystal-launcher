import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'models.dart';

enum TrainerError { notReady, windowsOnly, download, hash, start }

class TrainerException implements Exception {
  final TrainerError error;
  const TrainerException(this.error);
}

/// Downloads, checks and starts trainer exe files.
///
/// A trainer only runs when its SHA-256 matches the catalog, so a broken
/// or swapped download is never started.
class TrainerService {
  final Map<String, int> _pids = {};

  static String _clean(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9._-]'), '_');

  Future<Directory> _dirFor(Game g) async {
    final base = await getApplicationSupportDirectory();
    final sep = Platform.pathSeparator;
    final version = g.trainerVersion.isEmpty ? 'current' : _clean(g.trainerVersion);
    final dir = Directory('${base.path}${sep}trainers$sep${_clean(g.slug)}$sep$version');
    await dir.create(recursive: true);
    return dir;
  }

  Future<File> fileFor(Game g) async {
    final dir = await _dirFor(g);
    return File('${dir.path}${Platform.pathSeparator}${g.safeFileName}');
  }

  static Future<String> _hash(File f) async =>
      (await sha256.bind(f.openRead()).first).toString();

  /// Returns the checked trainer file, downloading it first if needed.
  /// [onProgress] gets 0..1, or null when the size is unknown.
  Future<File> ensure(Game g, {void Function(double? p)? onProgress}) async {
    if (!g.downloadable) throw const TrainerException(TrainerError.notReady);

    final target = await fileFor(g);
    if (await target.exists() && await _hash(target) == g.sha256) return target;

    final part = File('${target.path}.part');
    final client = http.Client();
    try {
      final res = await client
          .send(http.Request('GET', Uri.parse(g.url)))
          .timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) throw const TrainerException(TrainerError.download);

      final total = res.contentLength;
      var got = 0;
      final sink = part.openWrite();
      try {
        await for (final chunk in res.stream) {
          sink.add(chunk);
          got += chunk.length;
          onProgress?.call(total != null && total > 0 ? got / total : null);
        }
      } finally {
        await sink.close();
      }
    } on TrainerException {
      rethrow;
    } catch (_) {
      throw const TrainerException(TrainerError.download);
    } finally {
      client.close();
    }

    onProgress?.call(null);
    if (await _hash(part) != g.sha256) {
      await part.delete();
      throw const TrainerException(TrainerError.hash);
    }
    if (await target.exists()) await target.delete();
    return part.rename(target.path);
  }

  Future<void> start(Game g, {void Function(double? p)? onProgress}) async {
    if (!Platform.isWindows) throw const TrainerException(TrainerError.windowsOnly);
    final file = await ensure(g, onProgress: onProgress);
    try {
      final p = await Process.start(file.path, const [],
          workingDirectory: file.parent.path, mode: ProcessStartMode.detached);
      _pids[g.slug] = p.pid;
    } catch (_) {
      throw const TrainerException(TrainerError.start);
    }
  }

  /// Stops only the trainer this launcher started.
  Future<void> stop(Game g) async {
    final pid = _pids.remove(g.slug);
    if (pid == null || !Platform.isWindows) return;
    await Process.run('taskkill', ['/PID', '$pid', '/T', '/F']);
  }

  bool startedHere(Game g) => _pids.containsKey(g.slug);
  void forget(Game g) => _pids.remove(g.slug);
}
