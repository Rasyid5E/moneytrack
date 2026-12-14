# MoneyTrack · Pertemuan 3

## Akun, kategori, dan tag

Ketiga menu tersedia di **Profil** setelah pengguna membuka workspace. Gambar di bawah berasal dari pengujian widget Flutter dengan profil fiktif Rani dan SQLite dalam memori. Pengujian memakai ukuran layar 412 × 860 piksel logis.

### Akun keuangan

Dompet dimulai dengan saldo Rp 0 dan rekening BCA dengan Rp 5.000.000. Karena belum ada transaksi, total kedua akun aktif sama dengan jumlah saldo awalnya.

| Formulir akun bank | Daftar akun dan total saldo |
| --- | --- |
| ![Buat akun BCA](docs/pertemuan_3/Saldo-5000000.png) | ![Total saldo dua akun](docs/pertemuan_3/Akun.png) |

Nama rekening kemudian diubah menjadi BCA Utama. Setelah diarsipkan, rekening menghilang dari daftar aktif. Pemeriksaan SQLite memastikan baris akun tetap ada dengan nilai is_active sebesar 0.

### Format Rupiah saat mengetik

| 1 | 12 | 1200 | 12000 |
| --- | --- | --- | --- |
| ![Rp 1](docs/pertemuan_3/Saldo-1.png) | ![Rp 12](docs/pertemuan_3/Saldo-12.png) | ![Rp 1.200](docs/pertemuan_3/Saldo-1200.png) | ![Rp 12.000](docs/pertemuan_3/Saldo-12000.png) |

Nominal tersimpan sebagai bilangan bulat dalam rupiah. Saat digit terakhir pada Rp 12.000 dihapus, tampilan berubah menjadi Rp 1.200.

### Kategori bawaan dan kategori buatan pengguna

| Pengeluaran · 8 kategori | Pemasukan · 5 kategori |
| --- | --- |
| ![Pengeluaran](docs/pertemuan_3/Pengeluaran.png) | ![Pemasukan](docs/pertemuan_3/Pemasukan.png) |

Geser pegangan di kanan baris untuk mengubah urutan dalam tab aktif. Urutan tersimpan per workspace dan jenis kategori. Kategori sistem dapat dipindah, sedangkan nama, ikon, dan warnanya terkunci.

| Pencarian ikon | Kategori Kopi | Tag Kantor |
| --- | --- | --- |
| ![Pilih ikon kafe](docs/pertemuan_3/Ikon.png) | ![Kategori Kopi berwarna cokelat](docs/pertemuan_3/Kategori.png) | ![Kelola tag](docs/pertemuan_3/Tag.png) |

## Mengapa kategori sistem tidak boleh dihapus?

Pada pertemuan 7, laporan keuangan akan mengelompokkan transaksi berdasarkan kategori. Setiap transaksi menyimpan identitas kategori agar laporan bisa menemukan nama dan jenis yang sesuai. Misalnya, pengguna mencatat beberapa pengeluaran untuk Makan & Minum pada Januari. Jika kategori itu dihapus pada Februari, transaksi Januari masih menyimpan identitas yang sudah kehilangan pasangannya.

Dampaknya bergantung pada cara laporan mengambil data. Kueri yang mengharuskan kecocokan dengan tabel kategori dapat melewatkan transaksi tersebut. Akibatnya, jumlah pengeluaran pada grafik kategori bisa lebih kecil daripada total pada riwayat transaksi. Kueri yang tetap menyertakan semua transaksi mungkin menampilkan kelompok tanpa nama. Kedua keadaan itu menyulitkan pengguna ketika membandingkan pengeluaran antarbulan.

Membuat ulang kategori dengan nama yang sama juga belum tentu memulihkan laporan, karena kategori baru memperoleh identitas berbeda. MoneyTrack mempertahankan identitas kategori bawaan dengan menolak penghapusan dan perubahan kategori sistem di lapisan repository. Pemeriksaan ini tetap berlaku ketika pengguna membuka alamat halaman edit secara langsung.

Pengguna masih dapat memindahkan kategori yang sering dipakai ke posisi teratas. Pengurutan hanya mengubah kolom sort_order sehingga hubungan antara transaksi dan kategori tetap utuh. Ketika fitur transaksi ditambahkan, penghapusan kategori buatan pengguna yang sudah dipakai juga perlu ditangani, misalnya dengan meminta pengguna memilih kategori pengganti terlebih dahulu.

## Migrasi dan verifikasi

- Versi 3 menambahkan tabel accounts, categories, dan tags. Versi 4 menambahkan sort_order untuk tugas pengurutan.
- Workspace baru memperoleh 13 kategori dalam satu transaksi dengan pembuatan workspace dan keanggotaan pemilik. Kegagalan saat membuat kategori membatalkan seluruh operasi.
- Workspace versi 2 memperoleh kategori saat pertama diakses. Pengujian membuka dua jenis kategori bersamaan dan memeriksa bahwa jumlah kategori bawaan tetap 13.
- Pengujian migrasi versi 3 memeriksa akun, tag, kategori lama, serta urutan setelah database ditutup dan dibuka kembali.
- Pengujian antarmuka mencakup pengarsipan akun, pengurutan kategori dengan drag-and-drop, pemilihan ikon, serta pembuatan, perubahan, dan penghapusan kategori pribadi dan tag.

Jalankan `flutter analyze` dan `flutter test` dari direktori proyek untuk mengulang pemeriksaan.

### Hasil uji Chrome

Pada profil browser sementara, pengguna uji membuat workspace Rumah, lalu membuka Profil untuk menambahkan rekening bank BCA. Setelah rekening disimpan, total saldo menunjukkan Rp 5.000.000. Tab Pengeluaran memuat delapan kategori sistem. Pengujian web ini menggunakan IndexedDB dan tema gelap.

| Rekening BCA | Kategori pengeluaran |
| --- | --- |
| ![Saldo di Chrome](docs/pertemuan_3/Chrome-balance.png) | ![Kategori di Chrome](docs/pertemuan_3/Chrome-cat.png) |

Pemeriksaan akhir menemukan nol masalah pada Flutter Analyzer dan seluruh 23 tes lulus. Build web dan APK debug Android berhasil. APK belum diuji langsung pada HP fisik.
