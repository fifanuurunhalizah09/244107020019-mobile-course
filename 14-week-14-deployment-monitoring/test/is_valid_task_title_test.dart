import 'package:campus_notify/features/tasks/domain/task_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isValidTaskTitle', () {
    test('menerima judul yang berisi teks valid', () {
      // Arrange
      const input = 'Belajar Flutter';

      // Act
      final result = isValidTaskTitle(input);

      // Assert
      expect(result, isTrue);
    });

    test(
      'menerima judul dengan spasi di tepi jika isi tetap memenuhi batas',
      () {
        // Arrange
        const input = '  Baca materi  ';

        // Act
        final result = isValidTaskTitle(input);

        // Assert
        expect(result, isTrue);
      },
    );

    test('menolak teks kosong atau hanya spasi', () {
      expect(isValidTaskTitle(''), isFalse);
      expect(isValidTaskTitle('   '), isFalse);
      expect(isValidTaskTitle('\t\n '), isFalse);
    });

    test('memeriksa kasus tepi panjang minimum dan maksimum karakter', () {
      // Di bawah minimum (2 karakter)
      expect(isValidTaskTitle('ab'), isFalse);
      // Tepat batas minimum (3 karakter)
      expect(isValidTaskTitle('abc'), isTrue);

      // Tepat batas maksimum (100 karakter)
      final maxBoundary = 'a' * maxTaskTitleLength;
      expect(isValidTaskTitle(maxBoundary), isTrue);

      // Melebihi batas maksimum (101 karakter)
      final overBoundary = 'a' * (maxTaskTitleLength + 1);
      expect(isValidTaskTitle(overBoundary), isFalse);
    });
  });

  group('validateTaskTitle', () {
    test('mengembalikan null untuk judul yang valid', () {
      expect(validateTaskTitle('Kerjakan Kuis 12'), isNull);
    });

    test('mengembalikan pesan error spesifik untuk tiap kasus tidak valid', () {
      expect(validateTaskTitle(''), 'Judul tugas tidak boleh kosong');
      expect(validateTaskTitle('   '), 'Judul tugas tidak boleh kosong');
      expect(
        validateTaskTitle('ab'),
        'Judul tugas minimal $minTaskTitleLength karakter',
      );
      expect(
        validateTaskTitle('a' * (maxTaskTitleLength + 1)),
        'Judul tugas maksimal $maxTaskTitleLength karakter',
      );
    });
  });
}
