import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:food_delivery_app/core/data/services/location_service.dart';

class _LocationPlatform extends GeolocatorPlatform {
  int checks = 0;
  Completer<bool> availability = Completer<bool>();

  @override
  Future<bool> isLocationServiceEnabled() {
    checks++;
    return availability.future;
  }
}

void main() {
  late GeolocatorPlatform original;
  late _LocationPlatform platform;

  setUp(() {
    original = GeolocatorPlatform.instance;
    platform = _LocationPlatform();
    GeolocatorPlatform.instance = platform;
  });

  tearDown(() => GeolocatorPlatform.instance = original);

  test('concurrent location requests share work and later refresh can retry',
      () async {
    final service = LocationService();
    final first = service.initLocation();
    final second = service.initLocation();
    expect(platform.checks, 1);

    platform.availability.complete(false);
    await Future.wait([first, second]);
    expect(service.currentAddress.value, 'Location services disabled');

    platform.availability = Completer<bool>();
    final refresh = service.initLocation();
    expect(platform.checks, 2);
    platform.availability.complete(false);
    await refresh;
  });

  test('a failed location attempt does not block future requests', () async {
    final service = LocationService();
    final first = service.initLocation();
    platform.availability.completeError(StateError('GPS unavailable'));
    await first;

    platform.availability = Completer<bool>();
    final retry = service.initLocation();
    expect(platform.checks, 2);
    platform.availability.complete(false);
    await retry;
  });
}
