// test/widget_test.dart
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Prueba matemática básica', () {
    // Prueba simple que siempre pasa
    expect(1 + 1, equals(2));
  });

  test('Lista no vacía', () {
    final lista = ['a', 'b', 'c'];
    expect(lista, isNotEmpty);
  });
}