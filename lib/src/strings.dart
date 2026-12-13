/// UI text. English is the main language, Indonesian the second.
class T {
  final String lang;
  const T(this.lang);

  bool get id => lang == 'id';

  String get searchHint => id ? 'Cari game' : 'Search games';
  String get noGames => id ? 'Belum ada game.' : 'No games yet.';
  String get noMatch => id ? 'Game tidak ditemukan.' : 'No game found.';
  String get pickGame => id ? 'Pilih game di kiri.' : 'Pick a game on the left.';
  String get cheats => id ? 'Cheat' : 'Cheats';
  String get gameVersion => id ? 'Versi game' : 'Game version';
  String get tested => id ? 'Diuji' : 'Tested';
  String get trainerVersion => id ? 'Versi trainer' : 'Trainer version';
  String get gameRunning => id ? 'Game sedang jalan' : 'Game is running';
  String get gameNotRunning => id ? 'Game belum jalan' : 'Game is not running';
  String get start => id ? 'Jalankan trainer' : 'Start trainer';
  String get stop => id ? 'Matikan trainer' : 'Stop trainer';
  String get running => id ? 'Trainer aktif' : 'Trainer is on';
  String get downloading => id ? 'Mengunduh' : 'Downloading';
  String get verifying => id ? 'Mengecek file' : 'Checking file';
  String get sample => id ? 'Contoh' : 'Sample';
  String get notReady => id
      ? 'Trainer ini belum bisa diunduh.'
      : 'This trainer is not available yet.';
  String get hotkeyHint => id
      ? 'Jalankan game dulu, lalu trainer. Tekan hotkey di dalam game.'
      : 'Start the game first, then the trainer. Press the hotkeys in game.';
  String get offline => id
      ? 'Tidak bisa ambil daftar terbaru, memakai daftar tersimpan.'
      : "Couldn't get the latest list, using the saved one.";
  String get refresh => id ? 'Muat ulang' : 'Refresh';
  String get language => id ? 'EN' : 'ID';
  String get windowsOnly => id
      ? 'Trainer hanya jalan di Windows.'
      : 'Trainers only run on Windows.';
  String get hashFail => id
      ? 'File trainer tidak cocok dengan katalog, jadi dihapus dan tidak dijalankan.'
      : "The trainer file doesn't match the catalog, so it was deleted and not started.";
  String get downloadFail =>
      id ? 'Gagal mengunduh trainer.' : "Couldn't download the trainer.";
  String get startFail =>
      id ? 'Gagal menjalankan trainer.' : "Couldn't start the trainer.";
  String get offlineOnly => id
      ? 'Khusus mode single-player/offline. Jangan dipakai di mode online.'
      : 'Single-player and offline modes only. Do not use online.';
}
