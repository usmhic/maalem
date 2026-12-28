import 'package:flutter_test/flutter_test.dart';
import 'package:maalem/api/address.dart';

void main() {
  test('an https address is taken, without the slash at its end', () {
    expect(checkedAddress('https://maalem.example.com/'), 'https://maalem.example.com');
    expect(checkedAddress('https://example.com:8443/maalem'), 'https://example.com:8443/maalem');
  });

  test('the developer\'s own computer needs no certificate', () {
    for (final address in ['http://10.0.2.2:8000', 'http://localhost:8000', 'http://127.0.0.1:8000']) {
      expect(checkedAddress(address), address);
    }
  });

  test('nothing else is spoken to in the clear', () {
    for (final address in [
      'http://maalem.example.com',
      'http://192.168.1.20:8000',
      'http://localhost.example.com',
      'https://user:word@example.com',
      'https://example.com?next=1',
      'ftp://example.com',
      'example.com',
      'https://',
      '',
    ]) {
      expect(() => checkedAddress(address), throwsFormatException, reason: address);
    }
  });
}
