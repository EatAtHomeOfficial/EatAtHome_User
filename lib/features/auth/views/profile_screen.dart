import '../widgets/wallet_rewards_section.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/controllers/home_controller.dart';
import '../../../core/controllers/profile_controller.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/utils/widgets/locationList_modal.dart';
import '../../../core/data/services/location_service.dart';

class MyProfile extends StatefulWidget {
  const MyProfile({Key? key}) : super(key: key);

  @override
  State<MyProfile> createState() => _MyProfileState();
}

class _MyProfileState extends State<MyProfile> {
  static const orange = Color(0xFFFF710B);
  static const green = Color(0xFF00A878);
  late final ProfileController controller;
  late final HomeController home;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>()
        : Get.put(ProfileController());
    controller.fetchWalletRewards();
    controller.isEditable.value = true;
    home = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : Get.put(HomeController(initialTab: 0), permanent: true);
  }

  String get deliveryAddress {
    final selected =
        home.selectedAddress.value?['fullAddress']?.toString() ?? '';
    if (selected.isNotEmpty) return selected;
    return Get.find<LocationService>().currentAddress.value;
  }

  void _showAddressModal() {
    FocusScope.of(context).unfocus();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddressSelectionModal(),
    );
  }

  Widget card(Widget child, {Gradient? gradient}) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          gradient: gradient,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFF0E7DB)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x09000000), blurRadius: 14, offset: Offset(0, 4))
          ],
        ),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF7F2),
        surfaceTintColor: Colors.transparent,
        leading: Padding(
            padding: const EdgeInsets.all(8),
            child: IconButton.filledTonal(
                style: IconButton.styleFrom(backgroundColor: Colors.white),
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.chevron_left))),
        title: Text('My Profile',
            style:
                GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              card(
                  Column(children: [
                    Stack(children: [
                      Obx(() {
                        final ImageProvider? photo = controller
                                    .profileImage.value !=
                                null
                            ? FileImage(controller.profileImage.value!)
                                as ImageProvider
                            : controller.profileImageUrl.value.isNotEmpty
                                ? NetworkImage(controller.profileImageUrl.value)
                                : null;
                        return Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: orange, width: 2)),
                            child: CircleAvatar(
                                radius: 43,
                                backgroundColor: const Color(0xFFFFEACB),
                                backgroundImage: photo,
                                child: photo == null
                                    ? const Icon(Icons.person,
                                        size: 48, color: orange)
                                    : null));
                      }),
                      Positioned(
                          right: 0,
                          bottom: 0,
                          child: SizedBox(
                              width: 34,
                              height: 34,
                              child: IconButton(
                                  padding: EdgeInsets.zero,
                                  tooltip: 'Change profile photo',
                                  style: IconButton.styleFrom(
                                      backgroundColor: orange,
                                      foregroundColor: Colors.white,
                                      side: const BorderSide(
                                          color: Colors.white, width: 2)),
                                  onPressed: () => _showImagePickerSheet(
                                      context, controller),
                                  icon: const Icon(Icons.camera_alt_outlined,
                                      size: 16)))),
                    ]),
                    const SizedBox(height: 12),
                    Obx(() => Text(
                        controller.userName.value.isEmpty
                            ? 'Your profile'
                            : controller.userName.value,
                        style: GoogleFonts.playfairDisplay(
                            fontSize: 25, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center)),
                    const SizedBox(height: 4),
                    Obx(() => Text(controller.userEmail.value,
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12),
                        textAlign: TextAlign.center)),
                    const SizedBox(height: 20),
                    const Divider(color: Color(0xFFF0E7DB)),
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(
                          child: shortcut(Icons.receipt_long_outlined, 'ORDERS',
                              orange, AppRoutes.myOrders)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: shortcut(Icons.favorite_border, 'FAVORITES',
                              green, AppRoutes.favourites)),
                    ]),
                  ]),
                  gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFFFBEA),
                        Color(0xFFFFF1E1),
                        Colors.white
                      ])),
              const SizedBox(height: 16),
              ...[
                card(Row(children: [
                  const CircleAvatar(
                      radius: 18,
                      backgroundColor: Color(0xFFE6FFF3),
                      child: Icon(Icons.eco_outlined, color: green, size: 21)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        const Text('Veg Only Preference',
                            style: TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13)),
                        Obx(() => Text(
                            home.toggleValue.value &&
                                    home.vegPreference.value == 2
                                ? 'Pure veg kitchens only'
                                : 'Choose your vegetarian options',
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey))),
                      ])),
                  Obx(() => Switch(
                      value: home.toggleValue.value,
                      activeColor: green,
                      onChanged: (value) =>
                          home.handleVegToggle(context, value))),
                ])),
                const SizedBox(height: 16),
              ],
              card(Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Personal Information',
                        style: GoogleFonts.playfairDisplay(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    field('Full Name', controller.nameController,
                        Icons.person_outline, TextInputType.name),
                    field('Email Address', controller.emailController,
                        Icons.mail_outline, TextInputType.emailAddress),
                    field('Phone Number', controller.phoneController,
                        Icons.phone_outlined, TextInputType.phone,
                        readOnly: true),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Default Delivery Address',
                              style: TextStyle(fontSize: 12)),
                          TextButton(
                              onPressed: _showAddressModal,
                              child: const Text('Change',
                                  style:
                                      TextStyle(color: orange, fontSize: 12))),
                        ]),
                    Obx(() => Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF8F5),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFFDFC2)),
                          ),
                          child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.location_on_outlined,
                                    size: 19, color: orange),
                                const SizedBox(width: 12),
                                Expanded(
                                    child: Text(
                                  deliveryAddress.isEmpty
                                      ? 'Select a delivery address'
                                      : deliveryAddress,
                                  style: const TextStyle(fontSize: 14),
                                )),
                              ]),
                        )),
                    const SizedBox(height: 6),
                    Obx(() => Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                            gradient: const LinearGradient(
                                colors: [orange, Color(0xFFFFA000)]),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: const [
                              BoxShadow(
                                  color: Color(0x30FF710B),
                                  blurRadius: 12,
                                  offset: Offset(0, 5))
                            ]),
                        child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16)),
                            onPressed: controller.isLoading.value
                                ? null
                                : () async {
                                    FocusScope.of(context).unfocus();
                                    controller.addressController.text =
                                        deliveryAddress;
                                    await controller.updateProfile();
                                    controller.isEditable.value = true;
                                  },
                            child: controller.isLoading.value
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white))
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                        Text('Save Profile',
                                            style: TextStyle(
                                                fontWeight: FontWeight.w600)),
                                        SizedBox(width: 12),
                                        Icon(Icons.arrow_forward, size: 18)
                                      ])))),
                  ])),
              const SizedBox(height: 20),
              WalletRewardsSection(controller: controller),
              const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 10),
                  child: Text('PREFERENCES & KITCHENS',
                      style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 0.7,
                          color: Colors.black54,
                          fontWeight: FontWeight.w600))),
              card(Column(children: [
                menu(Icons.favorite_outline, 'Favorite Kitchens',
                    'Your saved kitchens', AppRoutes.favourites),
                const Divider(height: 24, color: Color(0xFFF0E7DB)),
                menu(
                    Icons.calendar_month_outlined,
                    'Meal Plan Subscriptions',
                    'View your subscription orders',
                    AppRoutes.subscriptionMyOrders),
              ])),
              const SizedBox(height: 14),
              TextButton.icon(
                  onPressed: () => Get.toNamed(AppRoutes.privacyPolicy),
                  icon: const Icon(Icons.verified_user_outlined,
                      size: 14, color: orange),
                  label: const Text('Privacy Policy',
                      style: TextStyle(color: orange, fontSize: 12))),
            ],
          )),
    );
  }

  Widget shortcut(IconData icon, String label, Color color, String route) =>
      Material(
          color: Colors.white.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Get.toNamed(route),
              child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  child: Column(children: [
                    Icon(icon, color: color),
                    const SizedBox(height: 6),
                    Text(label,
                        style: const TextStyle(
                            fontSize: 10,
                            letterSpacing: 1,
                            color: Colors.black54))
                  ]))));

  Widget menu(IconData icon, String title, String subtitle, String route) =>
      InkWell(
          onTap: () => Get.toNamed(route),
          child: Row(children: [
            CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFFFFEED3),
                child: Icon(icon, size: 18, color: orange)),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text(subtitle,
                      style: const TextStyle(fontSize: 11, color: Colors.grey)),
                ])),
            const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
          ]));

  Widget field(String? label, TextEditingController textController,
          IconData icon, TextInputType keyboard,
          {bool readOnly = false, int maxLines = 1}) =>
      Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (label != null) ...[
              Text(label, style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 7)
            ],
            TextFormField(
                controller: textController,
                readOnly: readOnly,
                keyboardType: keyboard,
                minLines: 1,
                maxLines: maxLines,
                style: const TextStyle(fontSize: 14),
                decoration: InputDecoration(
                    prefixIcon: Icon(icon,
                        size: 19, color: label == null ? orange : Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFFFAF8F5),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFFFDFC2))),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: orange)))),
          ]));

  void _showImagePickerSheet(
      BuildContext context, ProfileController controller) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) {
        return Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Select Profile Photo",
                  style: GoogleFonts.poppins(
                      fontSize: 16, fontWeight: FontWeight.w600)),
              Divider(),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text("Camera"),
                onTap: () {
                  controller.pickImage(ImageSource.camera);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo),
                title: Text("Gallery"),
                onTap: () {
                  controller.pickImage(ImageSource.gallery);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
