/// Text that comes in English and Indonesian: {"en": "...", "id": "..."}.
class Loc {
  final String en;
  final String id;
  const Loc(this.en, this.id);

  factory Loc.from(dynamic v) {
    if (v is Map) {
      final en = (v['en'] ?? v['id'] ?? '').toString();
      return Loc(en, (v['id'] ?? en).toString());
    }
    final s = (v ?? '').toString();
    return Loc(s, s);
  }

  String of(String lang) => lang == 'id' ? id : en;
}

class Cheat {
  final String hotkey;
  final Loc name;
  const Cheat(this.hotkey, this.name);

  factory Cheat.fromJson(Map<String, dynamic> j) =>
      Cheat((j['hotkey'] ?? '').toString(), Loc.from(j['name']));
}

class Game {
  final String slug;
  final String name;
  final Loc genre;
  final String gameVersion;
  final String tested;
  final String process;
  final String trainerVersion;
  final String file;
  final String url;
  final String sha256;
  final bool sample;
  final List<Cheat> cheats;
  final Loc notes;

  const Game({
    required this.slug,
    required this.name,
    required this.genre,
    required this.gameVersion,
    required this.tested,
    required this.process,
    required this.trainerVersion,
    required this.file,
    required this.url,
    required this.sha256,
    required this.sample,
    required this.cheats,
    required this.notes,
  });

  factory Game.fromJson(Map<String, dynamic> j) => Game(
        slug: (j['slug'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        genre: Loc.from(j['genre']),
        gameVersion: (j['game_version'] ?? '').toString(),
        tested: (j['tested'] ?? '').toString(),
        process: (j['process'] ?? '').toString(),
        trainerVersion: (j['trainer_version'] ?? '').toString(),
        file: (j['file'] ?? '').toString(),
        url: (j['url'] ?? '').toString(),
        sha256: (j['sha256'] ?? '').toString().toLowerCase(),
        sample: j['sample'] == true,
        cheats: ((j['cheats'] as List?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(Cheat.fromJson)
            .toList(),
        notes: Loc.from(j['notes']),
      );

  /// A trainer can be downloaded only with an https link and a real hash.
  bool get downloadable =>
      !sample &&
      url.startsWith('https://') &&
      RegExp(r'^[0-9a-f]{64}$').hasMatch(sha256) &&
      safeFileName.isNotEmpty;

  /// File name without folders, so a catalog entry can't write outside our folder.
  String get safeFileName {
    final base = file.split(RegExp(r'[\\/]')).last.trim();
    if (!RegExp(r'^[A-Za-z0-9._-]+\.exe$').hasMatch(base)) return '';
    return base;
  }

  String get initials {
    final words = name
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && w.toLowerCase() != 'sample')
        .toList();
    if (words.isEmpty) return '?';
    return words.take(2).map((w) => w[0].toUpperCase()).join();
  }
}

class Catalog {
  final String generated;
  final List<Game> games;
  const Catalog(this.generated, this.games);

  factory Catalog.fromJson(Map<String, dynamic> j) => Catalog(
        (j['generated'] ?? '').toString(),
        ((j['games'] as List?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(Game.fromJson)
            .where((g) => g.slug.isNotEmpty)
            .toList(),
      );
}
