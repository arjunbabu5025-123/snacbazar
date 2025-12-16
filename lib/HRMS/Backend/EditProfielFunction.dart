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
      SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Consumer<JobSeekerProfileProvider>(
          builder: (context, profileProvider, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SranKText(TxtName: "Update Profile"),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: SrankIcon(
                          icon: Icons.clear, color: CustomColor.jobtopBars),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Profile Picture
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundImage: profileProvider.imagePath != null
                              ? FileImage(File(profileProvider.imagePath!))
                              : NetworkImage(
                                      jobSeekerProfile.profilePicture ?? '')
                                  as ImageProvider,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 4,
                          child: GestureDetector(
                            onTap: () async {
                              final imagePath = await pickProfileImage();
                              if (imagePath != null) {
                                profileProvider.setImagePath(imagePath);
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: CircleAvatar(
                                radius: 18,
                                backgroundColor: Colors.white,
                                child: Icon(
                                  Icons.camera_alt_rounded,
                                  size: 18,
                                  color: CustomColor.jobtopBars,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Fields
                SranKText(TxtName: 'Full Name', Txtsize: 14),
                Hrmstextfields(
                    hintText: 'Full Name',
                    controller: profileProvider.nameController),
                SranKText(TxtName: 'Mobile No.', Txtsize: 14),
                Hrmstextfields(
                    hintText: 'Mobile No.',
                    controller: profileProvider.mobileController),
                SranKText(TxtName: 'State', Txtsize: 14),
                Hrmstextfields(
                    hintText: 'State',
                    controller: profileProvider.preferredStateController),
                SranKText(TxtName: 'City', Txtsize: 14),
                Hrmstextfields(
                    hintText: 'City',
                    controller: profileProvider.preferredDistrictController),
                const SizedBox(height: 20),
                Center(
                  child: SizedBox(
                    height: 40,
                    width: 100,
                    child: ModernButton(
                      text: 'Update',
                      onPressed: () async {
                        progress.show();
                        final profile = JobSeekerProfile(
                          srankId: UserRepository.getSUID().toString(),
                          fullName: profileProvider.nameController.text,
                          phoneNo: profileProvider.mobileController.text,
                          preferredState:
                              profileProvider.preferredStateController.text,
                          preferredDistrict:
                              profileProvider.preferredDistrictController.text,
                        );

                        final response =
                            await SrankBazaar.hrmsUserDetailsUpdate(
                          jobSeekerProfile: profile,
                          profilePicturePath: profileProvider.imagePath,
                        );

                        if (response != null && response.statusCode == 200) {
                          final body = await response.stream.bytesToString();
                          final data = jsonDecode(body);
                          if (data['status'] == true) {
                            showUpdateSnackBar(
                              context,
                              "🎊 Profile Updated 🎊",
                            );
                            onProfileUpdated();
                            progress.hide();
                            Navigator.pop(context);
                          }
                        } else {
                          progress.hide();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('❌ Failed to update profile')),
                          );
                        }
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ));
}

Future<String?> pickProfileImage() async {
  final picker = ImagePicker();
  final pickedFile = await picker.pickImage(source: ImageSource.gallery);

  return pickedFile?.path;
}
