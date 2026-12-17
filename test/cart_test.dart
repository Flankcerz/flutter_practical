import 'package:flutter_practical/models/cart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Cart cart;

  setUp(() => cart = Cart());

  test('новий кошик порожній', () {
    expect(cart.count, 0);
  });

  test('add без кількості додає 1', () {
    cart.add('apple');
    expect(cart.count, 1);
  });

  test('повторний add підсумовує кількість', () {
    cart.add('apple', 2);
    cart.add('apple', 3);
    expect(cart.count, 5);
  });

  test('remove видаляє товар повністю', () {
    cart.add('apple', 2);
    cart.add('pear');
    cart.remove('apple');
    expect(cart.count, 1);
  });

  test('нульова та від’ємна кількість кидають ArgumentError', () {
    expect(() => cart.add('apple', 0), throwsArgumentError);
    expect(() => cart.add('apple', -1), throwsArgumentError);
    expect(cart.count, 0);
  });
}
