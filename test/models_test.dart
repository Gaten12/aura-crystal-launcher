import 'package:aura_crystal_launcher/src/models.dart';
import 'package:flutter_test/flutter_test.dart';

Game _game({String file = 'Trainer.exe', String url = 'https://example.com/t.exe',
        String sha = 'a', bool sample = false}) =>
    Game.fromJson({
      'slug': 'x',
      'name': 'Sample Adventure Game',
      'file': file,
      'url': url,
      'sha256': sha,
      'sample': sample,
      'cheats': [
        {'hotkey': 'F1', 'name': {'en': 'Health', 'id': 'Nyawa'}}
      ],
    });

void main() {
  final realHash = 'a' * 64;

  test('needs https, a real hash and not a sample', () {
    expect(_game(sha: realHash).downloadable, isTrue);
    expect(_game(sha: 'REPLACE-WITH-FILE-HASH').downloadable, isFalse);
    expect(_game(sha: realHash, url: 'http://example.com/t.exe').downloadable, isFalse);
    expect(_game(sha: realHash, sample: true).downloadable, isFalse);
  });

  test('file name cannot leave the trainer folder', () {
    expect(_game(file: r'..\..\evil.exe').safeFileName, 'evil.exe');
    expect(_game(file: 'not-an-exe.bat').safeFileName, '');
    expect(_game(file: 'two words.exe').safeFileName, '');
  });

  test('localized text and initials', () {
    final g = _game();
    expect(g.cheats.first.name.of('id'), 'Nyawa');
    expect(g.cheats.first.name.of('en'), 'Health');
    expect(g.initials, 'AG');
  });
}
