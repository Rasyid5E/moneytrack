/// Data kategori bawaan MoneyTrack.
/// Akan dipakai di Pertemuan 2 saat user membuat workspace baru.
const defaultCategories = <({String name, String type, String icon})>[
  // Expense (pengeluaran)
  (name: 'Makan & Minum', type: 'expense', icon: 'restaurant'),
  (name: 'Transportasi', type: 'expense', icon: 'directions_car'),
  (name: 'Belanja', type: 'expense', icon: 'shopping_bag'),
  (name: 'Tagihan', type: 'expense', icon: 'receipt_long'),
  (name: 'Hiburan', type: 'expense', icon: 'movie'),
  (name: 'Kesehatan', type: 'expense', icon: 'local_hospital'),
  (name: 'Pendidikan', type: 'expense', icon: 'school'),
  (name: 'Lain-lain', type: 'expense', icon: 'more_horiz'),

  // Income (pemasukan)
  (name: 'Gaji', type: 'income', icon: 'payments'),
  (name: 'Bonus', type: 'income', icon: 'redeem'),
  (name: 'Investasi', type: 'income', icon: 'trending_up'),
  (name: 'Hadiah', type: 'income', icon: 'card_giftcard'),
  (name: 'Lain-lain', type: 'income', icon: 'more_horiz'),
];
