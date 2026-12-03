import 'package:flutter_test/flutter_test.dart';
import 'package:offpath/features/destination/open_in_maps.dart';

void main() {
  test('Maps link points at the exact coordinates', () {
    final uri = mapsUri(lat: 7.018, lng: 81.063);

    expect(uri.scheme, 'https');
    expect(uri.host, 'www.google.com');
    expect(uri.path, '/maps/search/');
    expect(uri.queryParameters['api'], '1');
    expect(uri.queryParameters['query'], '7.018,81.063');
  });

  test('negative coordinates are kept (south and west)', () {
    final uri = mapsUri(lat: -18.75, lng: -24.35);
    expect(uri.queryParameters['query'], '-18.75,-24.35');
  });

  test('0,0 counts as no location', () {
    expect(hasLocation(0, 0), isFalse);
    expect(hasLocation(7.018, 81.063), isTrue);
    expect(hasLocation(0, 20.138), isTrue); // on the equator is still real
  });
}