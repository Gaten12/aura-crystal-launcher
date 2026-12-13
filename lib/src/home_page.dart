import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'catalog_service.dart';
import 'config.dart';
import 'models.dart';
import 'process_watcher.dart';
import 'strings.dart';
import 'theme.dart';
import 'trainer_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

/// What a game's trainer is doing right now.
class _Job {
  final String label;
  final double? progress;
  const _Job(this.label, this.progress);
}

class _HomePageState extends State<HomePage> {
  final _catalogs = CatalogService();
  final _trainers = TrainerService();
  final _watcher = ProcessWatcher();

  List<Game> _games = const [];
  bool _loading = true;
  bool _fresh = true;
  String _lang = 'en';
  String _query = '';
  String? _selected;
  final Map<String, _Job> _jobs = {};
  final Map<String, String> _errors = {};

  T get t => T(_lang);

  @override
  void initState() {
    super.initState();
    _watcher.addListener(_onProcesses);
    _watcher.startWatching();
    _init();
  }

  @override
  void dispose() {
    _watcher.removeListener(_onProcesses);
    _watcher.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString('lang');
    if (lang != null && mounted) setState(() => _lang = lang);
    await _reload();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    final r = await _catalogs.load();
    if (!mounted) return;
    setState(() {
      _games = r.catalog.games;
      _fresh = r.fresh;
      _loading = false;
      if (_selected == null || !_games.any((g) => g.slug == _selected)) {
        _selected = _games.isEmpty ? null : _games.first.slug;
      }
    });
  }

  void _onProcesses() {
    // A trainer closed from its own window: forget its pid.
    for (final g in _games) {
      if (_trainers.startedHere(g) && !_watcher.isRunning(g.safeFileName)) {
        _trainers.forget(g);
      }
    }
    if (mounted) setState(() {});
  }

  Future<void> _toggleLang() async {
    final next = _lang == 'en' ? 'id' : 'en';
    setState(() => _lang = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', next);
  }

  Future<void> _start(Game g) async {
    setState(() {
      _errors.remove(g.slug);
      _jobs[g.slug] = _Job(t.downloading, null);
    });
    try {
      await _trainers.start(g, onProgress: (p) {
        if (!mounted) return;
        setState(() => _jobs[g.slug] =
            p == null ? _Job(t.verifying, null) : _Job(t.downloading, p));
      });
    } on TrainerException catch (e) {
      _errors[g.slug] = switch (e.error) {
        TrainerError.notReady => t.notReady,
        TrainerError.windowsOnly => t.windowsOnly,
        TrainerError.download => t.downloadFail,
        TrainerError.hash => t.hashFail,
        TrainerError.start => t.startFail,
      };
    } finally {
      if (mounted) setState(() => _jobs.remove(g.slug));
    }
  }

  Future<void> _stop(Game g) async {
    await _trainers.stop(g);
    if (mounted) setState(() {});
  }

  Future<void> _openDiscord() =>
      launchUrl(Uri.parse(AppConfig.discordUrl), mode: LaunchMode.externalApplication);

  List<Game> get _shown {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _games;
    return _games
        .where((g) =>
            g.name.toLowerCase().contains(q) ||
            g.genre.of(_lang).toLowerCase().contains(q))
        .toList();
  }

  Game? get _current {
    for (final g in _games) {
      if (g.slug == _selected) return g;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _topBar(),
          if (!_fresh && !_loading)
            Container(
              width: double.infinity,
              color: AC.malam3,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Text(t.offline, style: const TextStyle(color: AC.redup, fontSize: 12)),
            ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(width: 280, child: _sidebar()),
                      const VerticalDivider(width: 1, color: AC.garis),
                      Expanded(child: _detail()),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _topBar() => Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: const BoxDecoration(
          color: AC.malam2,
          border: Border(bottom: BorderSide(color: AC.garis)),
        ),
        child: Row(
          children: [
            ShaderMask(
              shaderCallback: (r) => AC.prism.createShader(r),
              child: const Icon(Icons.diamond_outlined, color: Colors.white),
            ),
            const SizedBox(width: 10),
            const Text(AppConfig.appName,
                style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.4)),
            const SizedBox(width: 8),
            const Text('v${AppConfig.version}',
                style: TextStyle(color: AC.redup, fontSize: 12)),
            const Spacer(),
            IconButton(
              tooltip: t.refresh,
              onPressed: _loading ? null : _reload,
              icon: const Icon(Icons.refresh, color: AC.redup),
            ),
            IconButton(
              tooltip: 'Discord',
              onPressed: _openDiscord,
              icon: const Icon(Icons.forum_outlined, color: AC.redup),
            ),
            TextButton(
              onPressed: _toggleLang,
              child: Text(t.language,
                  style: const TextStyle(color: AC.es, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );

  Widget _sidebar() {
    final games = _shown;
    return Container(
      color: AC.malam2,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: t.searchHint,
                prefixIcon: const Icon(Icons.search, size: 18),
              ),
            ),
          ),
          Expanded(
            child: games.isEmpty
                ? Center(
                    child: Text(_games.isEmpty ? t.noGames : t.noMatch,
                        style: const TextStyle(color: AC.redup)))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 12),
                    itemCount: games.length,
                    itemBuilder: (_, i) => _gameTile(games[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _gameTile(Game g) {
    final selected = g.slug == _selected;
    final gameOn = _watcher.isRunning(g.process);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Material(
        color: selected ? AC.malam3 : Colors.transparent,
        shape: const ChamferBorder(8),
        child: InkWell(
          customBorder: const ChamferBorder(8),
          onTap: () => setState(() => _selected = g.slug),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                _cover(g, 40),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(g.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(g.genre.of(_lang),
                          style: const TextStyle(color: AC.redup, fontSize: 12)),
                    ],
                  ),
                ),
                if (gameOn)
                  const Icon(Icons.circle, size: 8, color: AC.hijau),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cover(Game g, double size) {
    final c = coverColors(g.slug);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        shape: ChamferBorder(size / 5),
        gradient: LinearGradient(
            colors: c, begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Text(g.initials,
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: size * 0.36)),
    );
  }

  Widget _detail() {
    final g = _current;
    if (g == null) {
      return Center(child: Text(t.pickGame, style: const TextStyle(color: AC.redup)));
    }
    final gameOn = _watcher.isRunning(g.process);
    final trainerOn = _watcher.isRunning(g.safeFileName) || _trainers.startedHere(g);
    final job = _jobs[g.slug];
    final error = _errors[g.slug];

    return ListView(
      padding: const EdgeInsets.all(28),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cover(g, 88),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Flexible(
                      child: Text(g.name,
                          style: const TextStyle(
                              fontSize: 26, fontWeight: FontWeight.w800, height: 1.1)),
                    ),
                    if (g.sample) ...[
                      const SizedBox(width: 10),
                      _chip(t.sample, AC.mawar),
                    ],
                  ]),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 6, children: [
                    _chip(g.genre.of(_lang), AC.redup),
                    if (g.gameVersion.isNotEmpty)
                      _chip('${t.gameVersion} ${g.gameVersion}', AC.redup),
                    if (g.trainerVersion.isNotEmpty)
                      _chip('${t.trainerVersion} ${g.trainerVersion}', AC.redup),
                    if (g.tested.isNotEmpty) _chip('${t.tested} ${g.tested}', AC.redup),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Icon(Icons.circle, size: 9, color: gameOn ? AC.hijau : AC.garis),
                    const SizedBox(width: 6),
                    Text(gameOn ? t.gameRunning : t.gameNotRunning,
                        style: const TextStyle(color: AC.redup, fontSize: 13)),
                  ]),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _actionRow(g, trainerOn, job),
        if (error != null) ...[
          const SizedBox(height: 10),
          Text(error, style: const TextStyle(color: AC.mawar)),
        ],
        const SizedBox(height: 8),
        Text(t.hotkeyHint, style: const TextStyle(color: AC.redup, fontSize: 13)),
        const SizedBox(height: 24),
        Text(t.cheats.toUpperCase(),
            style: const TextStyle(
                color: AC.redup, fontSize: 12, letterSpacing: 1.4, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        for (final c in g.cheats) _cheatRow(c, trainerOn),
        if (g.notes.of(_lang).isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(g.notes.of(_lang), style: const TextStyle(color: AC.redup, height: 1.45)),
        ],
        const SizedBox(height: 20),
        Text(t.offlineOnly, style: const TextStyle(color: AC.redup, fontSize: 12)),
      ],
    );
  }

  Widget _actionRow(Game g, bool trainerOn, _Job? job) {
    if (job != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(job.progress == null
              ? job.label
              : '${job.label} ${(job.progress! * 100).round()}%'),
          const SizedBox(height: 8),
          SizedBox(
            width: 320,
            child: LinearProgressIndicator(
              value: job.progress,
              color: AC.es,
              backgroundColor: AC.malam3,
            ),
          ),
        ],
      );
    }
    if (trainerOn) {
      return Row(children: [
        _chip(t.running, AC.hijau),
        const SizedBox(width: 12),
        if (_trainers.startedHere(g))
          OutlinedButton(
            onPressed: () => _stop(g),
            style: OutlinedButton.styleFrom(
              foregroundColor: AC.teks,
              side: const BorderSide(color: AC.garis),
              shape: const ChamferBorder(8),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            ),
            child: Text(t.stop),
          ),
      ]);
    }
    final ready = g.downloadable;
    return Row(children: [
      FilledButton.icon(
        onPressed: ready ? () => _start(g) : null,
        icon: const Icon(Icons.play_arrow_rounded),
        label: Text(t.start, style: const TextStyle(fontWeight: FontWeight.w700)),
        style: FilledButton.styleFrom(
          backgroundColor: AC.es,
          foregroundColor: AC.malam,
          disabledBackgroundColor: AC.malam3,
          disabledForegroundColor: AC.redup,
          shape: const ChamferBorder(10),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
        ),
      ),
      if (!ready) ...[
        const SizedBox(width: 12),
        Flexible(child: Text(t.notReady, style: const TextStyle(color: AC.redup))),
      ],
    ]);
  }

  Widget _cheatRow(Cheat c, bool trainerOn) => Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: ShapeDecoration(
          color: AC.malam2,
          shape: const ChamferBorder(8),
        ),
        child: Row(children: [
          _keycap(c.hotkey),
          const SizedBox(width: 14),
          Expanded(child: Text(c.name.of(_lang))),
          Icon(Icons.circle, size: 8, color: trainerOn ? AC.es : AC.garis),
        ]),
      );

  Widget _keycap(String k) => Container(
        constraints: const BoxConstraints(minWidth: 40),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AC.malam3,
          borderRadius: BorderRadius.circular(5),
          border: const Border(
            top: BorderSide(color: AC.garis),
            left: BorderSide(color: AC.garis),
            right: BorderSide(color: AC.garis),
            bottom: BorderSide(color: AC.malam, width: 3),
          ),
        ),
        child: Text(k,
            style: const TextStyle(
                fontFamily: 'Consolas', fontWeight: FontWeight.w700, color: AC.esTerang)),
      );

  Widget _chip(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: color.withAlpha(128)),
        ),
        child: Text(text, style: TextStyle(color: color, fontSize: 12)),
      );
}
