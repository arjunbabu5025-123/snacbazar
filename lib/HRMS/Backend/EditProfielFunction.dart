import 'dart:io';


import '../../../CustomWidget/Modern.dart';
import '../../../UserRepository.dart';
import '../../../service/media_recovery_service.dart';
import '../../Comptech.dart';
import '../../CustomWidget/BottomSheets.dart';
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
                  SranKText(TxtName: "update_profile".tr),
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
              SranKText(TxtName: 'full_name'.tr,Txtsize: 16,),
              Hrmstextfields(
                hintText: 'full_name'.tr,
                controller: provider.nameController,
                errorText: provider.nameError,
              ),

              // Mobile
              SranKText(TxtName: 'mobile_no'.tr,Txtsize: 16,),
              Hrmstextfields(
                inputFormatters: [
                  LengthLimitingTextInputFormatter(10),
                  FilteringTextInputFormatter.digitsOnly,
                ],
                hintText: 'mobile_number'.tr,
                keyboardType: TextInputType.phone,
                controller: provider.mobileController,
                errorText: provider.mobileError,
              ),

              // State
              SranKText(TxtName: 'state'.tr,Txtsize: 16,),
              Hrmstextfields(
                hintText: 'state'.tr,
                controller: provider.preferredStateController,
                errorText: provider.stateError,
              ),

              // City
              SranKText(TxtName: 'city'.tr,Txtsize: 16,),
              Hrmstextfields(
                hintText: 'city'.tr,
                controller: provider.preferredDistrictController,
                errorText: provider.districtError,
              ),

              const SizedBox(height: 24),

              Center(
                child: SizedBox(
                  height: 40,
                  width: 120,
                  child: ModernButton(
                    text: 'update'.tr,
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
                            context, "profile_updated".tr);
                        onProfileUpdated();
                        Navigator.pop(context);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content:
                              Text('profile_update_failed'.tr)),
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
  await MediaRecoveryService.instance
      .markPendingMediaContext(MediaRecoveryContext.hrmsEditProfile);
  try {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
      maxWidth: 1024,
      maxHeight: 1024,
    );
    return pickedFile?.path;
  } catch (e) {
    debugPrint('HRMS pickProfileImage error: $e');
    return null;
  } finally {
    await MediaRecoveryService.instance.clearPendingMediaContext();
    await MediaRecoveryService.instance.discardNativePickerCache();
  }
}
