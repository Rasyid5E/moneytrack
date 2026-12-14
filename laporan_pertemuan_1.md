# MoneyTrack — Pertemuan 1

## Mengapa domain dipisahkan dari presentation?

Lapisan domain menyimpan aturan bisnis MoneyTrack, sedangkan lapisan presentation mengatur cara pengguna melihat dan memasukkan data. Misalnya, aturan bahwa nominal transaksi harus positif tetap berlaku saat pengguna mengisi formulir di ponsel maupun saat data masuk melalui fitur impor. Dengan menempatkan aturan itu di domain, kedua alur dapat memakai pemeriksaan yang sama. Pengembang juga bisa menguji nominal nol, negatif, dan positif dengan unit test Dart tanpa membuka emulator atau membuat widget.

Pemisahan ini memudahkan perubahan desain. Saat formulir transaksi dipindahkan dari halaman penuh ke dialog, aturan validasi tetap bisa digunakan. Sebaliknya, jika aturan anggaran berubah, pengembang cukup memperbarui logika terkait dan pengujiannya. Tim yang mengerjakan tampilan bisa fokus pada navigasi, pesan kesalahan, dan aksesibilitas. Batas tanggung jawab yang jelas juga membantu melacak masalah ketika saldo yang ditampilkan berbeda dari hasil perhitungan.

## Navigasi

Chrome menampilkan lima tab dalam tema gelap sesuai pengaturan sistem.

<img src="docs/screenshots/Chrome.png" width="320" alt="Home di Chrome dengan lima tab">

Berikut hasil render widget Flutter dalam tema terang saat pengujian perpindahan tab.

| Home | Transaksi | Anggaran | Laporan | Profil |
| --- | --- | --- | --- | --- |
| ![Home](docs/screenshots/Home.png) | ![Transaksi](docs/screenshots/Transaksi.png) | ![Anggaran](docs/screenshots/Anggaran.png) | ![Laporan](docs/screenshots/Laporan.png) | ![Profil](docs/screenshots/Profil.png) |

## Verifikasi database

Gambar berikut berasal dari pengujian widget Flutter di Windows dengan SQLite dalam memori. Pengujian menjalankan fungsi tombol pada layar DB Smoke Test. Drift menyimpan satu profil dan satu workspace, membaca ulang baris, memeriksa aliran data, lalu menghapus kedua baris uji. Tes terpisah mengulangi operasi dua kali dengan profil awal dan memastikan profil tersebut tetap tersimpan.

<img src="docs/screenshots/Database.png" width="320" alt="Hasil DB Smoke Test">

Untuk menguji penyimpanan perangkat, buka aplikasi Android dalam mode debug, pilih ikon database di kanan atas Home, lalu tekan **Jalankan Test**. Versi Chrome hanya menampilkan navigasi pada tahap ini.
