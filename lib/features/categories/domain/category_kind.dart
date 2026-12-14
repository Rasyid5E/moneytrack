/// Konstanta tipe kategori (sama dengan nilai di DB).
///
/// Mengapa pakai class, bukan enum?
/// - Enum tidak bisa dengan mudah disimpan/compare dengan String dari DB
/// - Class consts menghindari typo string di banyak tempat
class CategoryKind {
  CategoryKind._();

  static const String income = 'income';
  static const String expense = 'expense';

  static const List<String> all = [income, expense];

  static String label(String kind) =>
      kind == income ? 'Pemasukan' : 'Pengeluaran';
}
