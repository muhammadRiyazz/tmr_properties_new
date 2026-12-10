import 'package:flutter_test/flutter_test.dart';
import 'package:tmr_properties/core/utils/helpers.dart';

void main() {
  group('Helpers.normalizePhoneForDialer', () {
    test('strips 91 prefix from 12-digit WhatsApp Indian numbers', () {
      expect(Helpers.normalizePhoneForDialer('917012822146'), '7012822146');
      expect(Helpers.normalizePhoneForDialer('919947924959'), '9947924959');
      expect(Helpers.normalizePhoneForDialer('919074483020'), '9074483020');
    });

    test('strips +91, 0091, spaces, and Meta p: prefix cleanly', () {
      expect(Helpers.normalizePhoneForDialer('+91 99479 24959'), '9947924959');
      expect(Helpers.normalizePhoneForDialer('00919947924959'), '9947924959');
      expect(Helpers.normalizePhoneForDialer('p:+917012822146'), '7012822146');
      expect(Helpers.normalizePhoneForDialer('+91917012822146'), '7012822146');
      expect(Helpers.normalizePhoneForDialer('+9109947924959'), '9947924959');
    });

    test('keeps 10-digit Indian numbers and strips leading trunk 0', () {
      expect(Helpers.normalizePhoneForDialer('7034612195'), '7034612195');
      expect(Helpers.normalizePhoneForDialer('07356073555'), '7356073555');
    });

    test('preserves + for non-Indian international numbers', () {
      expect(Helpers.normalizePhoneForDialer('+971501234567'), '+971501234567');
      expect(Helpers.normalizePhoneForDialer('971501234567'), '+971501234567');
      expect(Helpers.normalizePhoneForDialer('00971501234567'), '+971501234567');
    });

    test('rejects invalid or dummy placeholder numbers', () {
      expect(Helpers.normalizePhoneForDialer(''), '');
      expect(Helpers.normalizePhoneForDialer('12345'), '');
      expect(Helpers.normalizePhoneForDialer('00000000800'), '');
    });
  });
}
