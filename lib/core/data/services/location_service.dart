import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

class LocationService extends GetxService {
  final Rx<Position?> currentPosition = Rx<Position?>(null);
  final RxString currentAddress = 'Current Location'.obs;
  final RxString currentLocality = 'Loading...'.obs;
  final logger = Logger();
  Future<void>? _locationRequest;

  @override
  void onInit() {
    super.onInit();
    initLocation();
  }

  Future<void> initLocation() async {
    // Startup and screen initialization can request the same GPS fix together.
    // Share that work, while allowing a later explicit refresh to get a new fix.
    if (_locationRequest != null) return _locationRequest!;
    final request = _loadCurrentLocation();
    _locationRequest = request;
    try {
      await request;
    } finally {
      _locationRequest = null;
    }
  }

  Future<void> _loadCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        currentAddress.value = 'Location services disabled';
        currentLocality.value = 'Unknown';
        logger.e('Location services disabled');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          currentAddress.value = 'Permission denied';
          currentLocality.value = 'Unknown';
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        currentAddress.value = 'Permission denied forever';
        currentLocality.value = 'Unknown';
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      currentPosition.value = position;

      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);
      Placemark place = placemarks.first;

      final fullAddress =
          '${place.street}, ${place.locality}, ${place.administrativeArea} - ${place.postalCode}';
      currentAddress.value =
          fullAddress.isNotEmpty ? fullAddress : 'Current Location';
      currentLocality.value = place.locality ?? 'Unknown';

      logger.i('Location updated: $fullAddress | ${place.locality}');
    } catch (e) {
      logger.e('Error loading location: $e');
      currentAddress.value = 'Current Location';
      currentLocality.value = 'Unknown';
    }
  }

  Future<Map<String, String>> getAddressFromLatLng(
      double latitude, double longitude) async {
    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(latitude, longitude);
      Placemark place = placemarks.first;
      return {
        'fullAddress':
            '${place.street}, ${place.locality}, ${place.administrativeArea} - ${place.postalCode}',
        'locality': place.locality ?? 'Unknown',
      };
    } catch (e) {
      logger.e('Geocoding error: $e');
      return {'fullAddress': 'Unknown', 'locality': 'Unknown'};
    }
  }
}
