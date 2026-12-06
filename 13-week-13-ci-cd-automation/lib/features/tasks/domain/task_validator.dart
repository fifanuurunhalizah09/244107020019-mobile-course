/// Panjang minimum dan maksimum judul tugas setelah whitespace dirapikan.
const int minTaskTitleLength = 3;
const int maxTaskTitleLength = 100;

/// Memeriksa apakah judul tugas valid setelah spasi awal dan akhir diabaikan.
bool isValidTaskTitle(String value) {
  final trimmed = value.trim();
  return trimmed.length >= minTaskTitleLength &&
      trimmed.length <= maxTaskTitleLength;
}

/// Mengembalikan pesan error validasi jika judul tugas tidak valid, atau `null` jika valid.
String? validateTaskTitle(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    return 'Judul tugas tidak boleh kosong';
  }
  if (trimmed.length < minTaskTitleLength) {
    return 'Judul tugas minimal $minTaskTitleLength karakter';
  }
  if (trimmed.length > maxTaskTitleLength) {
    return 'Judul tugas maksimal $maxTaskTitleLength karakter';
  }
  return null;
}
