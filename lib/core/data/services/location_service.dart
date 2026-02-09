// import 'package:geolocator/geolocator.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:get/get.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:logger/web.dart';

// import '../../controllers/home_controller.dart';

// class LocationService extends GetxService {
//   final Rx<Position?> currentPosition = Rx<Position?>(null);
//   final RxString currentAddress = '...'.obs;
//   final RxString currentLocality = 'Loading...'.obs;
//   final logger = Logger();

  

//   // Future<void> initLocation() async {
//   //   await _loadCurrentLocation();
//   // }

//   Future<void> initLocation() async {
//     try {
//       bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//       if (!serviceEnabled) {
//         logger.e('Location services are disabled');
//         currentAddress.value = 'Location services disabled';
//         currentLocality.value = 'Unknown';
//         return;
//       }

//       LocationPermission permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied) {
//         permission = await Geolocator.requestPermission();
//         if (permission == LocationPermission.denied) {
//           logger.e('Location permissions denied');
//           currentAddress.value = 'Location permissions denied';
//           currentLocality.value = 'Unknown';
//           return;
//         }
//       }

//       if (permission == LocationPermission.deniedForever) {
//         logger.e('Location permissions permanently denied');
//         currentAddress.value = 'Location permissions permanently denied';
//         currentLocality.value = 'Unknown';
//         return;
//       }

//       Position position = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.high,
//       );
//       currentPosition.value = position;

//       List<Placemark> placemarks = await placemarkFromCoordinates(
//         position.latitude,
//         position.longitude,
//       );
//       // _homeController.currentPosition.value = LatLng(  position.latitude,
//       //   position.longitude,);
//       Placemark placemark = placemarks.first;
//       currentAddress.value =
//           '${placemark.street}, ${placemark.locality}, ${placemark.administrativeArea} - ${placemark.postalCode}';
//       currentLocality.value = placemark.locality ?? 'Unknown';
//       logger.i('Current address: ${currentAddress.value}, Locality: ${currentLocality.value}');
//     } catch (e) {
//       logger.e('Error loading current location: $e');
//       currentAddress.value = 'Unable to fetch location';
//       currentLocality.value = 'Unknown';
//     }
//   }

//   Future<Map<String, String>> getAddressFromLatLng(double latitude, double longitude) async {
//     try {
//       List<Placemark> placemarks =
//           await placemarkFromCoordinates(latitude, longitude);
//       Placemark placemark = placemarks.first;
//       return {
//         'fullAddress':
//             '${placemark.street}, ${placemark.locality}, ${placemark.administrativeArea} - ${placemark.postalCode}',
//         'locality': placemark.locality ?? 'Unknown',
//       };
//     } catch (e) {
//       logger.e('Error geocoding lat/lng: $e');
//       return {
//         'fullAddress': 'Unable to fetch address',
//         'locality': 'Unknown',
//       };
//     }
//   }
// }
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

class LocationService extends GetxService {
  final Rx<Position?> currentPosition = Rx<Position?>(null);
  final RxString currentAddress = 'Current Location'.obs;
  final RxString currentLocality = 'Loading...'.obs;
  final logger = Logger();

  @override
  void onInit() {
    super.onInit();
    initLocation();
  }

  Future<void> initLocation() async {
    await _loadCurrentLocation();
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

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      currentPosition.value = position;

      List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      Placemark place = placemarks.first;

      final fullAddress = '${place.street}, ${place.locality}, ${place.administrativeArea} - ${place.postalCode}';
      currentAddress.value = fullAddress.isNotEmpty ? fullAddress : 'Current Location';
      currentLocality.value = place.locality ?? 'Unknown';

      logger.i('Location updated: $fullAddress | ${place.locality}');
    } catch (e) {
      logger.e('Error loading location: $e');
      currentAddress.value = 'Current Location';
      currentLocality.value = 'Unknown';
    }
  }

  Future<Map<String, String>> getAddressFromLatLng(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);
      Placemark place = placemarks.first;
      return {
        'fullAddress': '${place.street}, ${place.locality}, ${place.administrativeArea} - ${place.postalCode}',
        'locality': place.locality ?? 'Unknown',
      };
    } catch (e) {
      logger.e('Geocoding error: $e');
      return {'fullAddress': 'Unknown', 'locality': 'Unknown'};
    }
  }
}