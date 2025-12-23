import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../Constant/ConstantColor.dart';
import '../../../CustomWidget/Modern.dart';
import '../../../CustomWidget/SrankIconsButton.dart';
import '../../../CustomWidget/SrankText.dart';
import '../../../SrankBazaar.dart';
import '../../../UserRepository.dart';
import '../../Comptech.dart';
import '../../CustomWidget/BottomSheets.dart';
import '../../CustomWidget/ProgressBarCustom.dart';
import '../Layout/CustomLayout.dart';
import '../Layout/HRMSTextFields.dart';
import 'HRSMProfileUpdate.dart';
import 'Model/JobSeekerProfile.dart';

final progress = Progressbar();
// --------Edit Profile Funstion
void showEditProfileSheet({
  required BuildContext context,
  required JobSeekerProfile jobSeekerProfile,
  required JobSeekerProfileProvider profileProvider,
  required VoidCallback onProfileUpdated,
}) {
  profileProvider.nameController.text = jobSeekerProfile.fullName ?? '';
  profileProvider.mobileController.text = jobSeekerProfile.phoneNo ?? '';
  profileProvider.preferredStateController.text =
      jobSeekerProfile.preferredState ?? '';
  profileProvider.preferredDistrictController.text =
      jobSeekerProfile.preferredDistrict ?? '';

  onSheetShowContents(
    context,
    Consumer<JobSeekerProfileProvider>(
      builder: (context, provider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SranKText(TxtName: "Update Profile"),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: SrankIcon(
                      icon: Icons.clear,
                      color: CustomColor.jobtopBars,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Profile Image
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: provider.imagePath != null
                          ? FileImage(File(provider.imagePath!))
                          : NetworkImage(
                        jobSeekerProfile.profilePicture ?? '',
                      ) as ImageProvider,
                    ),
                    GestureDetector(
                      onTap: () async {
                        final image = await pickProfileImage();
                        if (image != null) {
                          provider.setImagePath(image);
                        }
                      },
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.camera_alt,
                          size: 18,
                          color: CustomColor.jobtopBars,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Full Name
              SranKText(TxtName: 'Full Name',Txtsize: 16,),
              Hrmstextfields(
                hintText: 'Full Name',
                controller: provider.nameController,
                errorText: provider.nameError,
              ),

              // Mobile
              SranKText(TxtName: 'Mobile No',Txtsize: 16,),
              Hrmstextfields(
                inputFormatters: [
                  LengthLimitingTextInputFormatter(10),
                  FilteringTextInputFormatter.digitsOnly,
                ],
                hintText: 'Mobile Number',
                keyboardType: TextInputType.phone,
                controller: provider.mobileController,
                errorText: provider.mobileError,
              ),

              // State
              SranKText(TxtName: 'State',Txtsize: 16,),
              Hrmstextfields(
                hintText: 'State',
                controller: provider.preferredStateController,
                errorText: provider.stateError,
              ),

              // City
              SranKText(TxtName: 'City',Txtsize: 16,),
              Hrmstextfields(
                hintText: 'City',
                controller: provider.preferredDistrictController,
                errorText: provider.districtError,
              ),

              const SizedBox(height: 24),

              Center(
                child: SizedBox(
                  height: 40,
                  width: 120,
                  child: ModernButton(
                    text: 'Update',
                    onPressed: () async {
                      final isValid = provider.validateAll();
                      if (!isValid) return;

                      progress.show();

                      final profile = JobSeekerProfile(
                        srankId: UserRepository.getSUID().toString(),
                        fullName: provider.nameController.text.trim(),
                        phoneNo: provider.mobileController.text.trim(),
                        preferredState:
                        provider.preferredStateController.text.trim(),
                        preferredDistrict:
                        provider.preferredDistrictController.text.trim(),
                      );

                      final response =
                      await SrankBazaar.hrmsUserDetailsUpdate(
                        jobSeekerProfile: profile,
                        profilePicturePath: provider.imagePath,
                      );

                      progress.hide();

                      if (response != null &&
                          response.statusCode == 200) {
                        showUpdateSnackBar(
                            context, "🎊 Profile Updated 🎊");
                        onProfileUpdated();
                        Navigator.pop(context);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content:
                              Text('❌ Failed to update profile')),
                        );
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}


Future<String?> pickProfileImage() async {
  final picker = ImagePicker();
  final pickedFile = await picker.pickImage(source: ImageSource.gallery);

  return pickedFile?.path;
}
