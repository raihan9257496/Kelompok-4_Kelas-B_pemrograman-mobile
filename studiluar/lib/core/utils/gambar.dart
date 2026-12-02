/// Alamat gambar dari layanan gratis tanpa API key. Semua dipakai dengan cadangan
/// (inisial atau kode) kalau offline atau gambar tidak ada.
abstract final class Gambar {
  /// Bendera dari flagcdn.com, kode ISO 2 huruf (sama dengan `code` Countries GraphQL).
  static String bendera(String kode) => 'https://flagcdn.com/w160/${kode.toLowerCase()}.png';

  /// Tag Hero bendera: baris negara → Detail negara.
  static String heroBendera(String kode) => 'bendera-$kode';

  /// Logo situs kampus dari layanan favicon Google. Domain = ID kampus di dataset.
  /// Kampus tanpa favicon mendapat 404, lalu kembali ke inisial.
  static String logoKampus(String domain) =>
      'https://www.google.com/s2/favicons?domain=$domain&sz=128';
}
