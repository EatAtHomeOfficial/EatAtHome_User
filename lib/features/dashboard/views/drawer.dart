import 'package:flutter/material.dart';
import 'package:freshchat_sdk/freshchat_user.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/web.dart';
import '../../../core/controllers/language_controller.dart';
import '../../../core/data/services/api_service.dart';
import '../../../core/data/services/storage_service.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/widgets/language_selection_dialog.dart';
import '../../../core/routes/app_router.dart';
import 'package:freshchat_sdk/freshchat_sdk.dart';

import '../../../core/utils/widgets/locationList_modal.dart';

class SideDrawer extends StatelessWidget {
  // final String? userName;
  // final String? phoneNumber;

  const SideDrawer({
    Key? key,
    // this.userName,
    // this.phoneNumber,
  }) : super(key: key);
  void _showAddressModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddressSelectionModal(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final logger = Logger();
    final apiService = Get.find<ApiService>();
    final storageService = Get.find<StorageService>();
    bool isLoggedIn = storageService.getUserToken() != null;
    String? userName;
    String? userMobileNumber;

    final Map<String, dynamic>? userProfile = storageService.getUserProfile();

    if (userProfile != null) {
      userName = userProfile["user_name"] ?? '';
      userMobileNumber = userProfile["user_mobile_number"] ?? "";
    }

    // Set Freshchat user info and start conversation
    void startFreshchatConversation() async {
      try {
        FreshchatUser user = await Freshchat.getUser;
        if (isLoggedIn && userProfile != null) {
          user.setFirstName(userName ?? 'John Doe');
          user.setPhone("+91", userMobileNumber ?? '1234567890');
          Freshchat.setUser(user);
          logger.i('Freshchat user set: $userName, $userMobileNumber');
        } else {
          user.setFirstName('Guest');
          Freshchat.setUser(user);
          logger.i('Freshchat user set: Guest');
        }
        Freshchat.sendMessage('support', 'Hello, I need help');
        Freshchat.showConversations(
            filteredViewTitle: "Premium Support", tags: ["premium"]);
      } catch (e) {
        logger.e('Error starting Freshchat conversation: $e');
        Get.snackbar('Error', 'Failed to start support chat');
      }
    }

    // Modular menu items
    final List<Widget> menuItems = [
      ListTile(
        leading: Icon(Icons.home, color: AppColors.greyColor),
        title: Text(
          'home'.tr,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        onTap: () {
          logger.i('Home menu tapped');
          Navigator.pop(context);
        },
      ),
      ListTile(
        leading: Icon(Icons.shopping_bag, color: AppColors.greyColor),
        title: Text(
          'my_orders'.tr,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        onTap: () {
          if (isLoggedIn) {
            logger.i('My Orders menu tapped');
            Navigator.pop(context);
            Get.toNamed(AppRoutes.myOrders);
          } else {
            Get.toNamed(AppRoutes.login);
          }
        },
      ),
      ListTile(
        leading: Icon(Icons.calendar_month, color: AppColors.greyColor),
        title: Text(
          'my_subscription'.tr,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        onTap: () {
          if (isLoggedIn) {
            logger.i('My Subscription Orders menu tapped');
            Navigator.pop(context);
            Get.toNamed(AppRoutes.subscriptionMyOrders);
          } else {
            Get.toNamed(AppRoutes.login);
          }
        },
      ),
      ListTile(
        leading: Icon(Icons.location_on, color: AppColors.greyColor),
        title: Text(
          'My Addresses'.tr,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        onTap: () {
          if (isLoggedIn) {
            logger.i('My Orders menu tapped');
            Navigator.pop(context);
            _showAddressModal(context);
            // Get.toNamed(AppRoutes.myAddresses);
          } else {
            Get.toNamed(AppRoutes.login);
          }
        },
      ),
      ListTile(
        leading: Icon(Icons.favorite, color: AppColors.greyColor),
        title: Text(
          'favourites'.tr,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        onTap: () {
          if (isLoggedIn) {
            logger.i('My Orders menu tapped');
            Navigator.pop(context);
            Get.toNamed(AppRoutes.favourites);
          } else {
            Get.toNamed(AppRoutes.login);
          }
        },
      ),
      ListTile(
        leading: Icon(Icons.support_agent, color: AppColors.greyColor),
        title: Text(
          'help_and_support'.tr,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        onTap: () {
          if (isLoggedIn) {
            logger.i('helpandsupport');
            startFreshchatConversation();

            Navigator.pop(context);
          } else {
            Get.toNamed(AppRoutes.login);
          }
        },
      ),
      ListTile(
        leading: Icon(Icons.language, color: AppColors.greyColor),
        title: Text(
          'language'.tr,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        trailing: Obx(() {
          final languageController = Get.find<LanguageController>();
          final currentLang =
              languageController.supportedLanguages.firstWhereOrNull(
            (lang) =>
                lang['code'] ==
                languageController.currentLocale.value.languageCode,
          );
          return Text(
            currentLang?['name'] ?? 'English',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.text_color4,
            ),
          );
        }),
        onTap: () {
          logger.i('Language menu tapped');
          Navigator.pop(context);
          Get.dialog(const LanguageSelectionDialog());
        },
      ),
      // ExpansionTile(
      //   leading: Icon(Icons.settings, color: AppColors.greyColor),
      //   title: Text(
      //     'Preference',
      //     style: GoogleFonts.poppins(
      //       fontSize: 16,
      //       fontWeight: FontWeight.w500,
      //       color: AppColors.textPrimary,
      //     ),
      //   ),
      //   children: [
      //     ListTile(
      //       leading: Icon(Icons.person, color: AppColors.greyColor),
      //       title: Text(
      //         'Profile',
      //         style: GoogleFonts.poppins(
      //           fontSize: 14,
      //           fontWeight: FontWeight.w400,
      //           color: AppColors.text_color4,
      //         ),
      //       ),
      //       onTap: () {
      // if (isLoggedIn) {

      //   Navigator.pop(context);
      //   Get.toNamed(AppRoutes.myProfile);
      // } else {
      //   Get.toNamed(AppRoutes.login);
      // }
      //       },
      //     ),
      //     ExpansionTile(
      //       leading: Icon(Icons.policy, color: AppColors.greyColor),
      //       title: Text(
      //         'Our Policy',
      //         style: GoogleFonts.poppins(
      //           fontSize: 14,
      //           fontWeight: FontWeight.w400,
      //           color: AppColors.text_color4,
      //         ),
      //       ),
      //       children: [
      //         ListTile(
      //           title: Text(
      //             'Privacy and Policy',
      //             style: GoogleFonts.poppins(
      //               fontSize: 12,
      //               fontWeight: FontWeight.w400,
      //               color: AppColors.text_color4,
      //             ),
      //           ),
      //           onTap: () {
      //             logger.i('Privacy and Policy tapped');
      //             // Navigator.pop(context);
      //             Get.toNamed(AppRoutes.privacyPolicy);
      //           },
      //         ),
      //         ListTile(
      //           title: Text(
      //             'Pricing & Checkout Policy',
      //             style: GoogleFonts.poppins(
      //               fontSize: 12,
      //               fontWeight: FontWeight.w400,
      //               color: AppColors.text_color4,
      //             ),
      //           ),
      //           onTap: () {
      //             logger.i('Pricing & Checkout Policy tapped');
      //             // Navigator.pop(context);
      //             Get.toNamed(AppRoutes.pricingPolicy);
      //           },
      //         ),
      //         ListTile(
      //           title: Text(
      //             'Refund & Cancellation Policy',
      //             style: GoogleFonts.poppins(
      //               fontSize: 12,
      //               fontWeight: FontWeight.w400,
      //               color: AppColors.text_color4,
      //             ),
      //           ),
      //           onTap: () {
      //             logger.i('Refund & Cancellation Policy tapped');
      //             // Navigator.pop(context);
      //             Get.toNamed(AppRoutes.refundPolicy);
      //           },
      //         ),
      //       ],
      //     ),
      //   ],
      // ),
      // if (isLoggedIn)
      //   ListTile(
      //     leading: Icon(Icons.delete, color: AppColors.greyColor),
      //     title: Text(
      //       'Delete Account',
      //       style: GoogleFonts.poppins(
      //         fontSize: 16,
      //         fontWeight: FontWeight.w500,
      //         color: AppColors.textPrimary,
      //       ),
      //     ),
      //     onTap: () {
      //       logger.i('Delete Account menu tapped');
      //       Navigator.pop(context);
      //       Get.toNamed(AppRoutes.deleteAccount);

      //     },
      //   ),
      if (!isLoggedIn)
        ListTile(
          leading: Icon(Icons.login, color: AppColors.greyColor),
          title: Text(
            'login'.tr,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          onTap: () {
            logger.i('Help and Support menu tapped');
            // Navigator.pop(context);
            Get.toNamed(AppRoutes.login);
          },
        ),
      if (!isLoggedIn)
        ListTile(
          leading: Icon(Icons.person_add, color: AppColors.greyColor),
          title: Text(
            'register'.tr,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          onTap: () {
            logger.i('Help and Support menu tapped');
            // Navigator.pop(context);
            Get.toNamed(AppRoutes.register);
          },
        ),
      if (isLoggedIn)
        ListTile(
          leading: Icon(Icons.logout, color: AppColors.greyColor),
          title: Text(
            'logout'.tr,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          onTap: () {
            logger.i('Logout menu tapped');
            Navigator.pop(context);
            // Add confirmation dialog
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text('confirm_logout'.tr,
                    style: GoogleFonts.poppins(fontSize: 18)),
                content: Text('are_you_sure_logout'.tr,
                    style: GoogleFonts.poppins(fontSize: 14)),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('cancel'.tr,
                        style: GoogleFonts.poppins(color: AppColors.primary)),
                  ),
                  TextButton(
                    onPressed: () async {
                      // Navigator.pop(context);
                      Navigator.pop(context);
                      final success = await apiService.logout();
                      if (success) {
                        // Clear user data
                        await storageService.removeUserToken();
                        await storageService.removeUserId();
                        await storageService.removeCurrentKitchenId();
                        await storageService.removeUserProfile();
                        Get.snackbar('Success', 'Logged out successfully');
                        // Get.offAllNamed(AppRoutes.introduction);
                        Get.offAllNamed(AppRoutes.dashboard,
                            arguments: {'initialIndex': 0});
                      } else {
                        Get.snackbar(
                          'Error',
                          'Failed to log out. Please try again.',
                          mainButton: TextButton(
                            onPressed: () async {
                              final success = await apiService.logout();
                              if (success) {
                                await storageService.removeUserToken();
                                await storageService.removeUserId();
                                await storageService.removeCurrentKitchenId();
                                Get.snackbar(
                                    'Success', 'Logged out successfully');
                                Get.offAllNamed(AppRoutes.dashboard);
                              }
                            },
                            child: Text('Retry',
                                style: GoogleFonts.poppins(
                                    color: AppColors.primary)),
                          ),
                        );
                      }
                      // Logout logic
                    },
                    child: Text('logout'.tr,
                        style: GoogleFonts.poppins(color: Colors.red)),
                  ),
                ],
              ),
            );
          },
        ),
    ];

    return Drawer(
      shape: BeveledRectangleBorder(),
      backgroundColor: AppColors.background,
      child: Container(
        decoration: BoxDecoration(
            image: DecorationImage(
                image: AssetImage(
                  "assets/img/sidemenu_bg.jpg",
                ),
                fit: BoxFit.fill)),
        child: Column(
          children: [
            // Grey header
            InkWell(
              onTap: () {
                if (isLoggedIn) {
                  Navigator.pop(context);
                  Get.toNamed(AppRoutes.myProfile);
                } else {
                  Get.toNamed(AppRoutes.login);
                }
              },
              child: SizedBox(
                height: 150,
                child: DrawerHeader(
                  child: storageService.getUserToken() != null
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 35,
                              backgroundColor: AppColors.primary,
                              child: CircleAvatar(
                                radius: 30,
                                backgroundColor: Colors.white,
                                child: Text(
                                  userName != null && userName.isNotEmpty
                                      ? userName[0].toUpperCase()
                                      : 'J',
                                  style: GoogleFonts.poppins(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                                // child: Icon(
                                //   Icons.person_3,
                                //   color: AppColors.primary,
                                // ),
                              ),
                            ),
                            Gap(10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  userName ?? 'John Doe',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const Gap(4),
                                Text(
                                  userMobileNumber ?? '+91 123-456-7890',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.text_color4,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Icon(
                              Icons.person,
                              color: AppColors.orangeColor,
                            ),
                            Gap(10),
                            Text(
                              "guest".tr,
                              style: GoogleFonts.poppins(
                                  color: AppColors.orangeColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold),
                            )
                          ],
                        ),
                ),
              ),
            ),
            // Container(
            //   height: 150,
            //   color: AppColors.greyColor.withOpacity(0.2),
            //   padding: const EdgeInsets.all(16.0),
            //   width: double.infinity,
            //   alignment: Alignment.bottomLeft,
            // child: storageService.getUserToken() != null
            //     ? Row(
            //       crossAxisAlignment: CrossAxisAlignment.center,
            //       children: [
            //         CircleAvatar(radius: 30,backgroundColor: Colors.amber,),
            //         Gap(10),
            //         Column(
            //             crossAxisAlignment: CrossAxisAlignment.start,
            //             mainAxisAlignment: MainAxisAlignment.center,
            //             children: [
            //               Text(
            //                 userName ?? 'John Doe',
            //                 style: GoogleFonts.poppins(
            //                   fontSize: 14,
            //                   fontWeight: FontWeight.w600,
            //                   color: AppColors.primary,
            //                 ),
            //               ),
            //               const Gap(4),
            //               Text(
            //                 userMobileNumber ?? '+91 123-456-7890',
            //                 style: GoogleFonts.poppins(
            //                   fontSize: 12,
            //                   fontWeight: FontWeight.w400,
            //                   color: AppColors.text_color4,
            //                 ),
            //               ),
            //             ],
            //           ),
            //       ],
            //     )
            //     : Row(
            //         children: [
            //           Icon(
            //             Icons.person,
            //             color: AppColors.orangeColor,
            //           ),
            //           Gap(10),
            //           Text(
            //             "Guest",
            //             style: GoogleFonts.poppins(
            //                 color: AppColors.orangeColor,
            //                 fontSize: 16,
            //                 fontWeight: FontWeight.bold),
            //           )
            //         ],
            //       ),
            // ),
            // Menu items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                children: menuItems,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 100),
              child: Image.asset(
                'assets/img/HOME-FOOD-LOGO1.png',
                width: 80,
                height: 80,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
