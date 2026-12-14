# MoneyTrack · Pertemuan 2

## Alur profil dan workspace

Gambar di bawah dihasilkan dari pengujian widget Flutter menggunakan profil fiktif Rani, SQLite dalam memori, penyimpanan aman tiruan, dan layanan biometrik simulasi. Setiap gambar dapat dibuka untuk melihat detail.

| Selamat datang | Buat profil | Buat PIN |
| --- | --- | --- |
| ![Welcome](docs/pertemuan_2/Welcome.png) | ![Profil baru](docs/pertemuan_2/ProfilBaru.png) | ![Buat PIN](docs/pertemuan_2/BuatPIN.png) |

| Workspace pertama | Pilihan workspace di Home | Pengaturan profil | Buka dengan PIN |
| --- | --- | --- | --- |
| ![Workspace](docs/pertemuan_2/Workspace.png) | ![Home](docs/pertemuan_2/Home.png) | ![Profil](docs/pertemuan_2/Profil.png) | ![PIN](docs/pertemuan_2/BukaPIN.png) |

## Verifikasi penyimpanan PIN

Gambar ini menampilkan hasil kueri langsung pada database uji. Kolom pin_hash berisi 64 karakter heksadesimal. Kolom pin_salt berisi 16 byte acak yang dikodekan dalam Base64. Setiap pengujian menghasilkan nilai berbeda.

```sql
SELECT display_name, pin_hash, pin_salt FROM app_profiles;
```

<img src="docs/pertemuan_2/Hash.png" alt="Hasil kueri app_profiles" width="360">

## Mengapa dua pengguna dengan PIN sama perlu salt berbeda?

Misalkan Rani dan Budi memilih PIN yang sama. Jika aplikasi hanya menghitung hash dari PIN, kedua baris profil akan memiliki nilai hash identik. Orang yang memperoleh salinan database bisa mengetahui bahwa kedua pengguna memakai PIN yang sama tanpa mengetahui angkanya. Ia juga bisa membandingkan satu hasil perhitungan dengan seluruh baris sekaligus.

MoneyTrack membuat salt acak untuk setiap profil dan membuat salt baru ketika pengguna mengganti PIN. Aplikasi menggabungkan salt dengan PIN sebelum menghitung hash. Karena masukan untuk Rani dan Budi berbeda, hasilnya juga berbeda meskipun PIN mereka sama. Saat pengguna masuk, aplikasi mengambil salt milik profil tersebut, menghitung ulang hash dari PIN yang dimasukkan, lalu membandingkannya dengan nilai tersimpan. Salt boleh disimpan bersama hash karena fungsinya memastikan setiap profil memiliki masukan yang unik.

Salt membuat tabel hash yang sudah dihitung sebelumnya sulit dipakai ulang untuk banyak profil. Namun, PIN enam digit hanya memiliki satu juta kemungkinan. SHA-256 yang digunakan dalam praktikum dapat dihitung dengan cepat. Batas lima percobaan hanya berlaku pada layar aplikasi. Untuk aplikasi keuangan produksi, gunakan fungsi khusus penyimpanan kata sandi seperti Argon2id dan perlindungan tambahan dari perangkat.

Rujukan teknis tersedia di [OWASP Password Storage Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html).

## Catatan pengujian perangkat

Untuk memeriksa biometrik, daftarkan sidik jari atau wajah pada perangkat yang mendukung, aktifkan Biometrik di Profil, lalu konfirmasi melalui sistem. Kunci aplikasi dan pastikan autentikasi bisa dibatalkan untuk kembali ke PIN. Gambar tombol biometrik hanya membuktikan tampilan pengaturan.

## Uji Chrome

Pengujian menggunakan profil browser sementara. Setelah membuat profil Rani dan workspace Rumah, aplikasi membuka Home. Memuat ulang halaman mengalihkan aplikasi ke layar PIN. Memasukkan PIN yang benar mengembalikan sesi ke Home dengan workspace yang sama. Database moneytrack tersedia di IndexedDB.

| Setelah membuat workspace | Setelah memuat ulang | Setelah verifikasi PIN |
| --- | --- | --- |
| ![Home](docs/pertemuan_2/Chrome-end.png) | ![PIN](docs/pertemuan_2/Chrome-reload.png) | ![Sesi dipulihkan](docs/pertemuan_2/Chrome-unlock.png) |

## Pengujian otomatis

Semua 10 tes Flutter lulus. Pengujian mencakup migrasi dari versi 1, pembatalan transaksi yang gagal, verifikasi dan perubahan PIN, akses workspace per profil, serta navigasi. Setelah lima kesalahan PIN, input terkunci selama 30 detik. Saat aplikasi terkunci, akses langsung ke Home, Profil, pembuatan workspace dan layar uji database tetap meminta PIN. Status biometrik diuji dengan simulasi, tanpa pemindaian fisik.


## Menjalankan ulang

Setelah menjalankan `flutter pub get`, gunakan `flutter run` untuk memilih emulator atau `flutter run -d chrome --web-port 51852` untuk web. Gunakan profil browser dan port yang sama agar penyimpanan situs tetap tersedia. Profil Android dan Chrome tersimpan terpisah.

Untuk membuat ulang kode tabel, jalankan `dart run build_runner build`. Gunakan `flutter test` untuk menguji aplikasi. Pengujian tidak mengubah data pengguna.

Versi web menggunakan [sqlite3.wasm dari rilis sqlite3.dart 3.9.3](https://github.com/simolus3/sqlite3.dart/releases/tag/sqlite3-3.9.3). SHA-256 berkas yang diperiksa adalah `e7451780e78c56ff864fe9317a0fbcd6aeb2e8de3beba7f5efd963202f7ec3d9`.
