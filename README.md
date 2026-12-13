# Aura Crystal Launcher

Launcher Windows (Flutter) untuk trainer Aura Crystal. Isinya:

- Daftar game diambil dari `https://<website>/catalog.json`. Kalau offline, pakai daftar terakhir yang tersimpan, atau `assets/catalog.json` bawaan.
- Tombol **Start trainer**: download exe trainer, cek SHA-256 sama dengan katalog, baru dijalankan. Kalau beda, file dihapus dan tidak dijalankan.
- Titik hijau kalau game atau trainer sedang jalan (dicek tiap 3 detik lewat `tasklist`).
- Tombol **Stop trainer** untuk trainer yang dijalankan dari launcher.
- Bahasa Inggris (utama) dan Indonesia, tombol EN/ID di kanan atas.

Hotkey cheat tetap diurus exe trainer-mu sendiri. Launcher cuma nampilin daftarnya.

## Build pertama kali (di Windows)

Butuh Flutter (channel stable, 3.22 ke atas) dan Visual Studio 2022 dengan workload "Desktop development with C++".

```powershell
cd aura-crystal-launcher
flutter create --platforms=windows --org com.auracrystal .
flutter pub get
flutter run -d windows
```

`flutter create .` cuma menambah folder `windows/`, file di `lib/` tidak ditimpa.

Habis itu, ganti judul dan ukuran jendela di `windows/runner/main.cpp`:

```cpp
Win32Window::Size size(1100, 700);
if (!window.Create(L"Aura Crystal", origin, size)) {
```

Build rilis:

```powershell
flutter build windows --release
```

Hasilnya satu folder `build\windows\x64\runner\Release\`. Zip seluruh isi folder itu (exe sendirian tidak jalan), upload ke GitHub Releases, lalu isi `download_url` di `site.json` website.

## Yang perlu diganti

- `lib/src/config.dart`: `siteUrl` ke alamat website asli, `version` tiap rilis.
- `assets/catalog.json`: salin dari `public/catalog.json` website setiap habis build website.

## Menambah trainer baru

Di `data/games.json` website, per game:

| Kolom | Isi |
|---|---|
| `file` | nama exe trainer, misal `AuraCrystal-NamaGame.exe` (huruf, angka, titik, minus, garis bawah saja) |
| `url` | link https langsung ke exe-nya, misal dari GitHub Releases |
| `sha256` | hasil `Get-FileHash .\file.exe -Algorithm SHA256` (huruf kecil semua) |
| `versi_trainer` | versi trainer, ganti tiap update supaya launcher download ulang |
| `proses` | nama exe game-nya, misal `Game.exe` (lihat di Task Manager > Details) |
| `contoh` | `false` |

Lalu `python3 build.py` dan deploy website. Launcher langsung dapat daftar baru.

Trainer yang `contoh: true`, atau belum punya `url` dan `sha256` yang benar, tampil di launcher tapi tombolnya mati.

## Catatan

- Antivirus dan SmartScreen sering curiga ke trainer dan exe baru tanpa tanda tangan digital. Itu normal, tapi bikin orang ragu, jadi taruh hasil scan VirusTotal di Discord.
- Kalau game-nya jalan sebagai Administrator, trainer juga perlu dijalankan sebagai Administrator.
- File trainer disimpan di `%APPDATA%\com.auracrystal\aura_crystal_launcher\trainers\`.
- Cek juga apakah jendela hitam (console) sempat muncul sekilas tiap 3 detik di build rilis. Kalau iya, kabari, nanti pengecekan proses diganti pakai API Windows langsung.
