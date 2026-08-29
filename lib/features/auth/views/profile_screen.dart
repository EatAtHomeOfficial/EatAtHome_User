import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/controllers/profile_controller.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/utils/constants/app_color_constants.dart';
import 'package:get/get.dart';

import '../../../core/utils/widgets/custom_TextFormField.dart';
import '../../../core/utils/widgets/custom_buttons.dart';

class MyProfile extends StatelessWidget {
  const MyProfile({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ProfileController controller =
        Get.put<ProfileController>(ProfileController());
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          "My Profile",
          style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.primary),
        ),
        centerTitle: true,
        backgroundColor: AppColors.background,
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            automaticallyImplyLeading: false,
            backgroundColor: AppColors.background,
            pinned: true,
            centerTitle: true,
            toolbarHeight: 200,
            title: Stack(
              clipBehavior: Clip.none,
              children: [
                Obx(() {
                  final imageProvider = controller.profileImage.value != null
                      ? FileImage(controller.profileImage.value!)
                          as ImageProvider
                      : (controller.profileImageUrl.value.isNotEmpty
                          ? NetworkImage(controller.profileImageUrl.value)
                          : null);

                  return CircleAvatar(
                    radius: 63,
                    backgroundColor: AppColors.primary,
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.white,
                      backgroundImage: imageProvider,
                      child: imageProvider == null
                          ? Icon(Icons.person_3, color: AppColors.primary)
                          : null,
                    ),
                  );
                }),
                // CircleAvatar(
                //   radius: 63,
                //   backgroundColor: AppColors.primary,
                //   child: CircleAvatar(
                //     radius: 60,
                //     backgroundColor: Colors.white,
                //     child: Icon(
                //       Icons.person_3,
                //       color: AppColors.primary,
                //     ),
                //   ),
                // ),

                Obx(() => Visibility(
                      visible: controller.isEditable.value,
                      child: Positioned(
                          right: 0,
                          bottom: 0,
                          child: GestureDetector(
                            onTap: () =>
                                _showImagePickerSheet(context, controller),
                            child: CircleAvatar(
                              radius: 23,
                              backgroundColor: AppColors.textColor,
                              child: CircleAvatar(
                                radius: 20,
                                backgroundColor: AppColors.background,
                                child: Icon(
                                  Icons.edit,
                                  color: AppColors.textColor,
                                ),
                              ),
                            ),
                          )),
                    ))
              ],
            ),
          ),
          SliverPadding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 32),
            sliver: SliverList(
                delegate: SliverChildListDelegate([
              _buildTextField(
                isEditable: controller.isEditable,
                title: "Name",
                controller: controller.nameController,
              ),
              Gap(10),
              _buildTextField(
                isEditable: controller.isEditable,
                title: "Email",
                controller: controller.emailController,
              ),
              Gap(10),
              _buildTextField(
                isEditable: controller.isEditable,
                title: "Phone",
                controller: controller.phoneController,
              ),
              Gap(10),
              _buildTextField(
                isEditable: controller.isEditable,
                title: "Address",
                controller: controller.addressController,
              ),
              Gap(30),
              Obx(() => CustomButton(
                  text: controller.isEditable.value ? "Update" : "Edit",
                  onPressed: () {
                    if (controller.isEditable.value) {
                      controller.updateProfile();
                    } else {
                      controller.isEditable(true);
                    }
                  }))
            ])),
          ),
          SliverFillRemaining(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: InkWell(
                  onTap: () {
                    Get.toNamed(AppRoutes.privacyPolicy);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.policy,
                        color: AppColors.primary,
                        size: 15,
                      ),
                      // Gap(8),
                      Text(
                        "Privacy Policy",
                        style: GoogleFonts.nunito(
                            color: AppColors.primary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      )
                    ],
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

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

  Widget _buildTextField({
    required String title,
    required TextEditingController controller,
    required RxBool isEditable,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        Gap(5),
        Obx(() => CustomTextFormField(
              hintText: "",
              controller: controller,
              enabled: isEditable.value,
            ))
      ],
    );
  }
}
