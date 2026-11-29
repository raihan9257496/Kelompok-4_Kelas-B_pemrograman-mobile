typedef ItemBelanja = Map<String, dynamic>;

void main() {
  const Map<String, int> katalogProduk = {
    'Beras': 12000,
    'Minyak Goreng': 15000,
    'Gula Pasir': 13000,
    'Telur': 28000,
    'Susu Kotak': 18000,
  };

  final List<ItemBelanja> keranjang = [
    {'produk': 'Beras', 'qty': 2},
    {'produk': 'Minyak Goreng', 'qty': 1},
    {'produk': 'Telur', 'qty': 3},
    {'produk': 'Susu Kotak', 'qty': 2},
  ];

  print('===== RINCIAN TRANSAKSI =====');

  final double totalSementara = prosesBelanja(katalogProduk, keranjang);
  final double diskonPersen = cekPersentaseDiskon(totalSementara);
  final double potonganHarga = totalSementara * (diskonPersen / 100);
  final double totalBayar = totalSementara - potonganHarga;

  print('-----------------------------');
  print('Subtotal      : Rp${totalSementara.toStringAsFixed(0)}');
  print('Potongan      : $diskonPersen% (Rp${potonganHarga.toStringAsFixed(0)})');
  print('-----------------------------');
  print('TOTAL BAYAR   : Rp${totalBayar.toStringAsFixed(0)}');
  print('=============================');
}

double prosesBelanja(
  Map<String, int> katalog,
  List<ItemBelanja> keranjang,
) {
  double akumulasi = 0;

  for (final barang in keranjang) {
    final String namaProduk = barang['produk'];
    final int qty = barang['qty'];
    final int? harga = katalog[namaProduk];

    if (harga != null) {
      final double subItem = (harga * qty).toDouble();
      akumulasi += subItem;
      print('${namaProduk.padRight(15)} x$qty  = Rp${subItem.toStringAsFixed(0)}');
    } else {
      print('${namaProduk.padRight(15)} => produk tidak tersedia, dilewati');
    }
  }

  return akumulasi;
}

double cekPersentaseDiskon(double totalBelanja) {
  if (totalBelanja >= 500000) return 20;
  if (totalBelanja >= 300000) return 15;
  if (totalBelanja >= 100000) return 10;
  if (totalBelanja >= 50000) return 5;
  return 0;
}