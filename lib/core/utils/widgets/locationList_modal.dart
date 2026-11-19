import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import '../../../features/auth/views/login_screen.dart';
import '../../controllers/home_controller.dart';
import '../../data/services/location_service.dart';
import '../../data/services/storage_service.dart';
import '../../routes/app_router.dart';
import '../constants/app_color_constants.dart';
import '../notification_helper.dart';

class AddressSelectionModal extends StatefulWidget {
  const AddressSelectionModal({Key? key}) : super(key: key);

  @override
  State<AddressSelectionModal> createState() => _AddressSelectionModalState();
}

class _AddressSelectionModalState extends State<AddressSelectionModal> {
  late final HomeController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<HomeController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        controller.fetchAddresses();
      }
    });
  }

  void _showDeleteConfirmationDialog(
      BuildContext context, HomeController controller, int index) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          title: Text(
            'Confirm Deletion',
            style: GoogleFonts.poppins(
                fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
          ),
          content: Text(
            'Are you sure you want to delete this address?',
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(colors: [
                  AppColors.primaryColororange,
                  AppColors.primaryColorLiteorange
                ]),
              ),
              child: TextButton(
                onPressed: () {
                  controller.removeAddress(index);
                  Navigator.of(dialogContext).pop();
                },
                child: Text(
                  'Delete',
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final LocationService locationService = Get.find<LocationService>();
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                    const Gap(5),
                    Text(
                      'Select a Location',
                      style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.black),
                    ),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(10)),
                child: Column(
                  children: [
                    InkWell(
                      onTap: () {
                        controller.logger.i(
                            'Selected current location: ${locationService.currentAddress.value}');
                        controller.selectAddress({
                          'type': 'Current',
                          'fullAddress': locationService.currentAddress.value,
                          'phone': 'N/A',
                          'latitude':
                              locationService.currentPosition.value?.latitude,
                          'longitude':
                              locationService.currentPosition.value?.longitude,
                        });
                        controller.selectedAddressId.value = 0;
                        Navigator.pop(context);
                      },
                      child: Row(
                        children: [
                          Icon(Icons.my_location_outlined,
                              color: Colors.redAccent),
                          const Gap(10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Use Current Location',
                                  style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600),
                                ),
                                Obx(() => Text(
                                      locationService.currentAddress.value,
                                      style: GoogleFonts.poppins(
                                          fontSize: 12, color: Colors.grey),
                                    )),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                    InkWell(
                      onTap: () {
                        final StorageService storageService =
                            Get.find<StorageService>();
                        if (storageService.isLoggedIn()) {
                          Get.toNamed(AppRoutes.addAddress);
                        } else {
                          Get.off(() => const LoginScreen());
                        }
                      },
                      child: Row(
                        children: [
                          Icon(Icons.add, color: AppColors.primary),
                          const Gap(10),
                          Text(
                            'Add Address',
                            style: GoogleFonts.poppins(
                                fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Obx(() => controller.isLoading.value
                    ? Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: controller.savedAddresses.length,
                        itemBuilder: (context, index) {
                          final address = controller.savedAddresses[index];
                          return InkWell(
                            onTap: () {
                              controller.selectAddress(address);
                              // FIXED: Safely handle null id
                              controller.selectedAddressId.value =
                                  address['id'] != 0 ? address['id'] as int : 0;
                              Navigator.pop(context);
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              padding: const EdgeInsets.all(10),
                              // FIXED: Safely handle null id for highlighting
                              decoration: BoxDecoration(
                                color: controller.selectedAddressId.value ==
                                        (address['id'] != 0
                                            ? address['id'] as int
                                            : 0)
                                    ? AppColors.primary.withOpacity(0.1)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                      color: Colors.grey.withOpacity(0.2),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2)),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.primary.withOpacity(0.1),
                                    ),
                                    child: Icon(Icons.location_on,
                                        color: AppColors.primary, size: 20),
                                  ),
                                  const Gap(10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          address['type'] ?? 'Home',
                                          style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600),
                                        ),
                                        Text(
                                          address['fullAddress'] ?? '',
                                          style: GoogleFonts.poppins(
                                              fontSize: 12, color: Colors.grey),
                                        ),
                                        Text(
                                          address['phone'] ?? '',
                                          style: GoogleFonts.poppins(
                                              fontSize: 12, color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      // FIXED: Only navigate to edit if id is not null
                                      if (address['id'] != null) {
                                        Get.toNamed(AppRoutes.addAddress,
                                            arguments: {'address': address});
                                      } else {
                                        NotificationHelper.show('Error',
                                            'Cannot edit address with invalid ID');
                                      }
                                    },
                                    icon: Icon(Icons.edit,
                                        color: AppColors.primary),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        _showDeleteConfirmationDialog(
                                            context, controller, index),
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      )),
              ),
            ],
          ),
        );
      },
    );
  }
}
