# Catatan Drift

1. AppProfile mewakili satu baris lengkap hasil pembacaan tabel app_profiles. AppProfilesCompanion mewakili nilai kolom untuk operasi insert atau update, termasuk kolom yang boleh dilewati.
2. Value membedakan kolom yang sengaja diisi dari kolom yang dilewati. Pada update, Value(null) mengosongkan pinHash, sedangkan Value.absent() mempertahankan nilai lama. Konstruktor AppProfilesCompanion.insert menerima id, displayName, dan createdAt secara langsung karena ketiganya wajib.
3. build_runner membuat ulang app_database.g.dart dari definisi tabel. Edit manual bisa hilang atau membuat pemetaan berbeda dari skema. Ubah sumber tabel dan migrasinya, lalu jalankan kembali dart run build_runner build.
