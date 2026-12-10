import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_autocomplete_text_field/google_places_autocomplete_text_field.dart';
import '../../../core/controllers/home_controller.dart';
import '../../../core/data/services/location_service.dart';
import '../../../core/data/services/storage_service.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/notification_helper.dart';

class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({Key? key}) : super(key: key);

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  void _showAddressConfirmationModal(
      BuildContext context,
      HomeController controller,
      LocationService locationService,
      LatLng selectedPosition,
      String selectedAddress,
      String selectedLocality,
      [Map<String, dynamic>? addressToEdit]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      enableDrag: true,
      builder: (context) => AddressConfirmationModal(
        controller: controller,
        locationService: locationService,
        selectedPosition: selectedPosition,
        selectedAddress: selectedAddress,
        selectedLocality: selectedLocality,
        addressToEdit: addressToEdit,
      ),
      routeSettings: const RouteSettings(name: '/address_confirmation'),
    );
  }

  final HomeController controller = Get.find<HomeController>();
  final LocationService locationService = Get.find<LocationService>();
  final Map<String, dynamic>? addressToEdit = Get.arguments?['address'];
  final String googleApiKey = 'AIzaSyBGUohy_OtC6wVf-66IBM849onQsalqqfc';
  final TextEditingController addressController = TextEditingController();
  final Rx<LatLng> selectedPosition =
      Rx<LatLng>(const LatLng(13.0827, 80.2707));
  final RxString selectedAddress = RxString('Select an address');
  final RxString selectedLocality = RxString('Unknown');
  GoogleMapController? mapController;

  LatLng _cameraPosition = const LatLng(13.0827, 80.2707);
  int _lookupGeneration = 0;

  @override
  void initState() {
    super.initState();
    final addressToEdit = this.addressToEdit;
    if (addressToEdit != null) {
      selectedPosition.value = LatLng(addressToEdit['latitude'] ?? 13.0827,
          addressToEdit['longitude'] ?? 80.2707);
      selectedAddress.value =
          addressToEdit['fullAddress'] ?? 'Select an address';
      selectedLocality.value = controller.selectedLocality.value;
      addressController.text = selectedAddress.value;
    } else if (controller.selectedAddress.value != null) {
      selectedPosition.value = LatLng(
        controller.selectedAddress.value!['latitude'] ?? 13.0827,
        controller.selectedAddress.value!['longitude'] ?? 80.2707,
      );
      selectedAddress.value =
          controller.selectedAddress.value!['fullAddress'] ??
              'Select an address';
      selectedLocality.value = controller.selectedLocality.value;
      addressController.text = selectedAddress.value;
    } else if (locationService.currentPosition.value != null) {
      selectedPosition.value = LatLng(
        locationService.currentPosition.value!.latitude,
        locationService.currentPosition.value!.longitude,
      );
      selectedAddress.value = locationService.currentAddress.value;
      selectedLocality.value = locationService.currentLocality.value;
      addressController.text = selectedAddress.value;
    }

    _cameraPosition = selectedPosition.value;
  }

  @override
  void dispose() {
    ++_lookupGeneration;
    addressController.dispose();
    mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Get.back();
            controller.logger.i('Back button pressed');
          },
        ),
        title: Text(
          addressToEdit != null
              ? 'Edit Delivery Address'
              : 'Confirm Delivery Address',
          style: GoogleFonts.poppins(
              fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
        ),
        centerTitle: true,
        backgroundColor: AppColors.splashBackground,
      ),
      body: Stack(
        children: [
          Obx(() => GoogleMap(
                initialCameraPosition:
                    CameraPosition(target: selectedPosition.value, zoom: 15),
                markers: const {}, // No markers on the map itself
                circles: {
                  Circle(
                    circleId: const CircleId('selected_area'),
                    center: selectedPosition.value,
                    radius: 20, // 100 meters radius
                    fillColor: Colors.blue.withOpacity(0.2),
                    strokeColor: Colors.blue,
                    strokeWidth: 2,
                  ),
                },
                onMapCreated: (GoogleMapController ctrl) {
                  mapController = ctrl;
                  controller.logger.i('Map created');
                },
                onCameraMove: (CameraPosition position) {
                  // Update selected position as map moves
                  _cameraPosition = position.target;
                  ++_lookupGeneration;
                },
                // myLocationEnabled: true,
                // myLocationButtonEnabled: true,
                onCameraIdle: () async {
                  // Publish the final camera position once per gesture.
                  selectedPosition.value = _cameraPosition;
                  final generation = ++_lookupGeneration;
                  final addressData =
                      await locationService.getAddressFromLatLng(
                    selectedPosition.value.latitude,
                    selectedPosition.value.longitude,
                  );

                  if (!mounted || generation != _lookupGeneration) return;
                  selectedAddress.value = addressData['fullAddress']!;
                  selectedLocality.value = addressData['locality']!;
                  addressController.text = selectedAddress.value;
                  controller.logger.i(
                      'Map idle, address updated: ${selectedAddress.value}, locality: ${selectedLocality.value}');
                },
              )),
          // Fixed center pin
          Center(
            child: Icon(
              Icons.location_on,
              color: Colors.red,
              size: 48,
            ),
          ),
          // Pin shadow for better visibility
          // Center(
          //   child: Transform.translate(
          //     offset: const Offset(0, -24), // Offset to point's tip
          //     child: Container(
          //       width: 12,
          //       height: 12,
          //       decoration: BoxDecoration(
          //         shape: BoxShape.circle,
          //         color: Colors.black.withOpacity(0.2),
          //         boxShadow: [
          //           BoxShadow(
          //             color: Colors.black.withOpacity(0.2),
          //             blurRadius: 4,
          //           ),
          //         ],
          //       ),
          //     ),
          //   ),
          // ),
          Positioned(
            top: 10,
            left: 15,
            right: 15,
            child: GooglePlacesAutoCompleteTextFormField(
              googleAPIKey: googleApiKey,
              textEditingController: addressController,
              debounceTime: 600,
              fetchCoordinates: true,
              onSuggestionClicked: (prediction) async {
                addressController.text = prediction.description ?? '';
                addressController.selection = TextSelection.fromPosition(
                    TextPosition(offset: addressController.text.length));
                selectedAddress.value =
                    prediction.description ?? 'Select an address';
                controller.logger
                    .i('Suggestion clicked: ${selectedAddress.value}');
              },
              onPlaceDetailsWithCoordinatesReceived: (prediction) async {
                if (prediction.lat != null && prediction.lng != null) {
                  final generation = ++_lookupGeneration;
                  selectedPosition.value = LatLng(double.parse(prediction.lat!),
                      double.parse(prediction.lng!));
                  final addressData =
                      await locationService.getAddressFromLatLng(
                    double.parse(prediction.lat!),
                    double.parse(prediction.lng!),
                  );
                  if (!mounted || generation != _lookupGeneration) return;
                  selectedAddress.value =
                      prediction.description ?? 'Select an address';
                  selectedLocality.value = addressData['locality']!;
                  addressController.text = selectedAddress.value;
                  mapController?.animateCamera(
                      CameraUpdate.newLatLng(selectedPosition.value));
                  controller.logger.i(
                      'Place details received: ${selectedAddress.value}, locality: ${selectedLocality.value}');
                }
              },
              decoration: InputDecoration(
                hintText: 'Search for an address',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none),
                prefixIcon: const Icon(Icons.search),
              ),
              maxLines: 1,
              textInputAction: TextInputAction.search,
              enableSuggestions: true,
              autofocus: false,
              onError: (error) {
                NotificationHelper.show(
                  '',
                  'Could not find that address. Please try again.',
                  isError: true,
                );
                controller.logger.e('Autocomplete error: $error');
              },
              validator: (value) => value == null || value.isEmpty
                  ? 'Please enter an address'
                  : null,
            ),
          ),
          Positioned(
            bottom: 100,
            left: 20,
            right: 20,
            child: Obx(() => Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2))
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.location_on,
                          color: AppColors.primary, size: 24),
                      const Gap(10),
                      Expanded(
                        child: Text(
                          selectedAddress.value,
                          style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black),
                        ),
                      ),
                    ],
                  ),
                )),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: ElevatedButton(
              onPressed: () {
                if (selectedAddress.value != 'Select an address' &&
                    selectedAddress.value != 'Loading...' &&
                    selectedAddress.value != 'Unable to fetch address') {
                  _showAddressConfirmationModal(
                    context,
                    controller,
                    locationService,
                    selectedPosition.value,
                    selectedAddress.value,
                    selectedLocality.value,
                    addressToEdit,
                  );
                } else {
                  NotificationHelper.show(
                      'Error', 'Please select a valid address',
                      isError: true);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: Text(
                addressToEdit != null ? 'Update Address' : 'Confirm Address',
                style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AddressConfirmationModal extends StatefulWidget {
  final HomeController controller;
  final LocationService locationService;
  final LatLng selectedPosition;
  final String selectedAddress;
  final String selectedLocality;
  final Map<String, dynamic>? addressToEdit;

  const AddressConfirmationModal({
    Key? key,
    required this.controller,
    required this.locationService,
    required this.selectedPosition,
    required this.selectedAddress,
    required this.selectedLocality,
    this.addressToEdit,
  }) : super(key: key);

  @override
  _AddressConfirmationModalState createState() =>
      _AddressConfirmationModalState();
}

class _AddressConfirmationModalState extends State<AddressConfirmationModal> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController receiverNameController = TextEditingController();
  final TextEditingController receiverContactController =
      TextEditingController();
  final TextEditingController flatHouseController = TextEditingController();
  final TextEditingController fullAddressController = TextEditingController();
  String? selectedAddressType;
  bool isDefault = false;
  bool orderForSomeone = false;
  String savedName = '';
  String savedPhone = '';

  @override
  void initState() {
    super.initState();
    fullAddressController.text = widget.selectedAddress;

    final storageService = Get.find<StorageService>();
    final Map<String, dynamic>? userProfile = storageService.getUserProfile();
    savedName = userProfile?['user_name']?.toString() ?? '';
    savedPhone = userProfile?['user_mobile_number']?.toString() ?? '';

    if (widget.addressToEdit != null) {
      receiverNameController.text = widget.addressToEdit!['receiverName'] ?? '';
      receiverContactController.text = widget.addressToEdit!['phone'] ?? '';
      flatHouseController.text = widget.addressToEdit!['flatHouse'] ?? '';
      selectedAddressType = widget.addressToEdit!['type'] ?? 'Home';
      isDefault = widget.addressToEdit!['isDefault'] == 1;
    } else {
      receiverNameController.text = savedName;
      receiverContactController.text = savedPhone;
      selectedAddressType = 'Home';
    }
  }

  @override
  void dispose() {
    receiverNameController.dispose();
    receiverContactController.dispose();
    flatHouseController.dispose();
    fullAddressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Form(
            key: _formKey,
            child: ListView(
              controller: scrollController,
              physics: const ClampingScrollPhysics(),
              shrinkWrap: true,
              children: [
                Text(
                  widget.addressToEdit != null
                      ? 'Edit Address'
                      : 'Enter Complete Address',
                  style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.black),
                ),
                const Gap(10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: orderForSomeone
                        ? AppColors.primary.withOpacity(0.06)
                        : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: orderForSomeone
                          ? AppColors.primary.withOpacity(0.25)
                          : Colors.grey.shade200,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: orderForSomeone
                              ? AppColors.primary
                              : Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.person_add_alt_1_rounded,
                          color: orderForSomeone
                              ? Colors.white
                              : AppColors.primary,
                          size: 18,
                        ),
                      ),
                      const Gap(12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Order for someone',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            const Gap(2),
                            Text(
                              'Use a different recipient name and phone',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: orderForSomeone,
                        onChanged: (value) {
                          setState(() {
                            orderForSomeone = value;
                            if (orderForSomeone) {
                              receiverNameController.clear();
                              receiverContactController.clear();
                            } else {
                              receiverNameController.text =
                                  widget.addressToEdit != null
                                      ? widget.addressToEdit!['receiverName']
                                              ?.toString() ??
                                          ''
                                      : savedName;
                              receiverContactController.text =
                                  widget.addressToEdit != null
                                      ? widget.addressToEdit!['phone']
                                              ?.toString() ??
                                          ''
                                      : savedPhone;
                            }
                          });
                          widget.controller.logger
                              .i('Order for someone: $orderForSomeone');
                        },
                        activeColor: Colors.white,
                        activeTrackColor: AppColors.primary,
                      ),
                    ],
                  ),
                ),
                const Gap(10),
                Text(
                  'Save address as',
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.black),
                ),
                const Gap(10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: ['Home', 'Work', 'Hotel', 'Other'].map((type) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedAddressType = type;
                        });
                        widget.controller.logger
                            .i('Selected address type: $type');
                      },
                      child: Container(
                        width: 80,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: selectedAddressType == type
                              ? AppColors.primary.withOpacity(0.1)
                              : Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: selectedAddressType == type
                                  ? AppColors.primary
                                  : Colors.grey),
                        ),
                        child: Center(
                          child: Text(
                            type,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: selectedAddressType == type
                                  ? AppColors.primary
                                  : Colors.black,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const Gap(15),
                TextFormField(
                  controller: receiverNameController,
                  readOnly: !(orderForSomeone || widget.addressToEdit != null),
                  decoration: InputDecoration(
                    labelText: 'Receiver Name',
                    labelStyle:
                        GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Please enter receiver name'
                      : null,
                ),
                const Gap(10),
                TextFormField(
                  controller: receiverContactController,
                  readOnly: !(orderForSomeone || widget.addressToEdit != null),
                  decoration: InputDecoration(
                    labelText: 'Receiver Contact',
                    labelStyle:
                        GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter receiver contact';
                    }
                    if (!RegExp(r'^\d{10}$').hasMatch(value)) {
                      return 'Please enter a valid 10-digit phone number';
                    }
                    return null;
                  },
                ),
                const Gap(10),
                TextFormField(
                  controller: flatHouseController,
                  decoration: InputDecoration(
                    labelText: 'Flat/House No./Floor/Building',
                    labelStyle:
                        GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Please enter flat/house details'
                      : null,
                ),
                const Gap(10),
                TextFormField(
                  controller: fullAddressController,
                  decoration: InputDecoration(
                    labelText: 'Full Address',
                    labelStyle:
                        GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Please enter full address'
                      : null,
                ),
                const Gap(10),
                CheckboxListTile(
                  title: Text(
                    'Set as default address',
                    style: GoogleFonts.poppins(
                        fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  value: isDefault,
                  onChanged: (value) {
                    setState(() {
                      isDefault = value ?? false;
                    });
                    widget.controller.logger.i('Set as default: $isDefault');
                  },
                  activeColor: AppColors.primary,
                ),
                const Gap(20),
                ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate() &&
                        selectedAddressType != null) {
                      final newAddress = {
                        'type': selectedAddressType,
                        'fullAddress': fullAddressController.text,
                        'phone': receiverContactController.text,
                        'flatHouse': flatHouseController.text,
                        'receiverName': receiverNameController.text,
                        'latitude': widget.selectedPosition.latitude,
                        'longitude': widget.selectedPosition.longitude,
                        'isDefault': isDefault ? 1 : 0,
                        // FIXED: Only include id if addressToEdit exists and has a valid id
                        if (widget.addressToEdit != null &&
                            widget.addressToEdit!['id'] != null)
                          'id': widget.addressToEdit!['id'] as int,
                      };
                      if (widget.addressToEdit != null &&
                          widget.addressToEdit!['id'] != null) {
                        await widget.controller.updateAddress(
                            widget.addressToEdit!['id'] as int, newAddress);
                      } else {
                        await widget.controller.addAddress(newAddress);
                      }
                      Navigator.pop(context); // Close modal
                      Get.back(); // Return to previous screen
                    } else {
                      NotificationHelper.show(
                        'Error',
                        selectedAddressType == null
                            ? 'Please select an address type'
                            : 'Please fill all fields correctly',
                        isError: true,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: Text(
                    widget.addressToEdit != null ? 'Update' : 'Confirm',
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
