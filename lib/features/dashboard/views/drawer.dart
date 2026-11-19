import 'package:flutter/material.dart';
import 'package:freshchat_sdk/freshchat_user.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/web.dart';
import '../../../core/controllers/language_controller.dart';
import '../../../core/controllers/profile_controller.dart';
import '../../../core/data/services/api_service.dart';
import '../../../core/data/services/storage_service.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import '../../../core/utils/widgets/language_selection_dialog.dart';
import '../../../core/routes/app_router.dart';
import 'package:freshchat_sdk/freshchat_sdk.dart';

import '../../../core/utils/widgets/locationList_modal.dart';
import '../../../core/utils/notification_helper.dart';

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
        NotificationHelper.show('Error', 'Failed to start support chat');
      }
    }

    // Modular menu items
    final List<Widget> menuItems = [
      _menuTile(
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
      _menuTile(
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
      _menuTile(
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
      _menuTile(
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
      // _menuTile(
      //   leading: Icon(Icons.favorite, color: AppColors.greyColor),
      //   title: Text(
      //     'favourites'.tr,
      //     style: GoogleFonts.poppins(
      //       fontSize: 16,
      //       fontWeight: FontWeight.w500,
      //       color: AppColors.textPrimary,
      //     ),
      //   ),
      //   onTap: () {
      //     if (isLoggedIn) {
      //       logger.i('My Orders menu tapped');
      //       Navigator.pop(context);
      //       Get.toNamed(AppRoutes.favourites);
      //     } else {
      //       Get.toNamed(AppRoutes.login);
      //     }
      //   },
      // ),
      _menuTile(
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
      _menuTile(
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
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F6FF),
              border: Border.all(color: const Color(0xFFD5E5FF)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 76),
                child: Text(currentLang?['name'] ?? 'English',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: const Color(0xFF2864ED))),
              ),
              const Icon(Icons.keyboard_arrow_down,
                  size: 14, color: Color(0xFF2864ED)),
            ]),
          );
        }),
        onTap: () {
          logger.i('Language menu tapped');
          Navigator.pop(context);
          Get.dialog(const LanguageSelectionDialog());
        },
      ),
      if (!isLoggedIn)
        _menuTile(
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
        _menuTile(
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
        _menuTile(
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
                        // Get.offAllNamed(AppRoutes.introduction);
                        Get.offAllNamed(AppRoutes.dashboard,
                            arguments: {'initialIndex': 0});
                      } else {
                        NotificationHelper.show(
                          'Error',
                          'Failed to log out. Please try again.',
                          mainButton: TextButton(
                            onPressed: () async {
                              final success = await apiService.logout();
                              if (success) {
                                await storageService.removeUserToken();
                                await storageService.removeUserId();
                                await storageService.removeCurrentKitchenId();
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

    return Padding(
      padding: const EdgeInsets.only(right: 12, top: 12, bottom: 12),
      child: Drawer(
        width: MediaQuery.sizeOf(context).width * 0.78,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(32)),
        ),
        clipBehavior: Clip.antiAlias,
        backgroundColor: const Color(0xFFFFFCF7),
        child: SafeArea(
          child: Column(children: [
            InkWell(
              onTap: () {
                if (isLoggedIn) {
                  Navigator.pop(context);
                  Get.toNamed(AppRoutes.myProfile);
                } else {
                  Get.toNamed(AppRoutes.login);
                }
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 18, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFFF6DF),
                          border: Border.all(
                              color: const Color(0xFFFF6818), width: 1.5),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                            isLoggedIn &&
                                    userName != null &&
                                    userName.isNotEmpty
                                ? userName.characters.first.toUpperCase()
                                : 'G',
                            style: GoogleFonts.poppins(
                                fontSize: 23,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFFFF5900))),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(
                                isLoggedIn
                                    ? (userName?.isNotEmpty == true
                                        ? userName!
                                        : 'My Profile'.tr)
                                    : 'guest'.tr,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFFF5900))),
                            const SizedBox(height: 3),
                            Text(
                                isLoggedIn
                                    ? userMobileNumber ?? ''
                                    : 'login'.tr,
                                style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: const Color(0xFF77716B))),
                          ])),
                      Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFEBDD),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.chevron_right,
                            color: Color(0xFFFF5900), size: 22),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
            if (isLoggedIn) ...[
              const SizedBox(height: 7),
              Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20),
                    child: const _DrawerWalletRewards(),
                  )),
              const SizedBox(height: 7),
            ],
            const Divider(height: 1, color: Color(0xFFF0EBE3)),
            Expanded(
                child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              children: menuItems,
            )),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 20),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFF0EBE3))),
                gradient: LinearGradient(
                    colors: [Color(0xFFFFF9E9), Color(0xFFFFFCF7)]),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Image.asset('assets/img/HOME-FOOD-LOGO1.png',
                    width: 68, height: 54, fit: BoxFit.contain),
                const SizedBox(height: 7),
                Text('HOME FOOD INDIA',
                    style: GoogleFonts.poppins(
                        fontSize: 11,
                        letterSpacing: 1.8,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF332D28))),
                const SizedBox(height: 3),
                Text('“Fresh home food, made with love”',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.lora(
                        fontSize: 10,
                        fontStyle: FontStyle.italic,
                        color: const Color(0xFF878079))),
                const SizedBox(height: 7),
                Text('Handcrafted for Foodies',
                    style: GoogleFonts.poppins(
                        fontSize: 9, color: const Color(0xFFA29C95))),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _menuTile(
      {required Icon leading,
      required Text title,
      Widget? trailing,
      required VoidCallback onTap}) {
    final selected = leading.icon == Icons.home;
    final logout = leading.icon == Icons.logout;
    const orange = Color(0xFFFF5900);
    final tile = Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        minLeadingWidth: 28,
        horizontalTitleGap: 12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: selected ? const Color(0xFFFFF5EA) : Colors.transparent,
        leading: Container(
          width: 30,
          height: 32,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFEBDD) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(leading.icon,
              size: 20,
              color: selected || logout ? orange : const Color(0xFF827C76)),
        ),
        title: Text(title.data ?? '',
            style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: logout ? orange : const Color(0xFF37322E))),
        trailing: trailing ??
            (selected
                ? const Icon(Icons.circle, color: orange, size: 6)
                : null),
        onTap: onTap,
      ),
    );
    if (!logout) return tile;
    return Column(children: [
      const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Divider(height: 1, color: Color(0xFFF0EBE3))),
      tile,
    ]);
  }
}

class _DrawerWalletRewards extends StatefulWidget {
  const _DrawerWalletRewards();

  @override
  State<_DrawerWalletRewards> createState() => _DrawerWalletRewardsState();
}

class _DrawerWalletRewardsState extends State<_DrawerWalletRewards> {
  late final ProfileController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>()
        : Get.put(ProfileController());
    controller.fetchWalletRewards();
  }

  @override
  Widget build(BuildContext context) => Obx(() {
        final rewards = controller.walletRewards.value;
        final label = rewards == null
            ? controller.rewardsError.value.isNotEmpty
                ? 'Rewards unavailable'
                : 'Loading rewards...'
            : '${rewards.rewardPoints == rewards.rewardPoints.roundToDouble() ? rewards.rewardPoints.toInt() : rewards.rewardPoints} points';
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF5E8),
            border: Border.all(color: const Color(0xFFFFE2C4)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.stars_rounded,
                  size: 15, color: Color(0xFFFF710B)),
              const SizedBox(width: 4),
              const Expanded(
                child: Text(
                  'Wallet & Rewards',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF77716B),
                  ),
                ),
              ),
              // const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFF5900),
                  ),
                ),
              ),
            ],
          ),
        );
      });
}
