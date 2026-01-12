import 'package:flutter/material.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart'; // Add this import
import 'package:srankbazaar/Comptech.dart';

import 'package:srankbazaar/UserRepository.dart';
import '../../Constant/ConstantString.dart';
import '../../CustomHelperClass/DecorationFuntion.dart';
import '../../CustomWidget/AlertDialog.dart';
import '../../CustomWidget/BottomSheets.dart';
import '../../CustomWidget/ProgressBarCustom.dart';
import '../../Database/DBHelper.dart';
import '../../Route/RoutesNames.dart';
import 'BackEnd/AccountProvider.dart';
import '../UpdateProfile.dart';
import 'BackEnd/Constant.dart';
import 'FrontEnd/ExpandableSection.dart';
import 'FrontEnd/MenuGridSection.dart';
import 'FrontEnd/ProfileAccount.dart';

class Account extends StatelessWidget {
  const Account({super.key});
  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;
    final theme = Theme.of(context);

    return Container(
        decoration: BoxDecoration(
          gradient: appMainVerticalGradient,
        ),
        child: SafeArea(
          child: user == null
              ? const Center(
                  child: PlatformProgress(size: 30),
                )
              : SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ✅ Fixed Top bar
                      Padding(
                        padding:
                            const EdgeInsets.only(left: 20, bottom: 5, top: 5),
                        child: Text(
                          'account'.tr,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.zero,
                          children: [
                            // Profile card
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: ProfileAccount(user: user),
                            ),

                            // Menu grid
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: MenuGridSection(
                                items: menuItems,
                                user: user,
                                onTap: (int value) {
                                  switch (value) {
                                    case 0:
                                      Get.toNamed(Routes.business);
                                      break;
                                    case 1:
                                      if (UserRepository.getSUID() == null) {
                                        Get.toNamed(Routes.login);
                                        return;
                                      }
                                      if (userProvider.hasBusiness) {
                                        Get.toNamed(Routes.jobHiring);
                                      } else {
                                        Get.toNamed(Routes.humanResource);
                                      }
                                      break;
                                    case 2:
                                      if (user.profilePicture ==
                                              'https://srankbazaar.com//images/User%20defult%20logo.jpg' ||
                                          user.address == '') {
                                        onSheetShowContents(context,
                                            digitalInformation(context, user));
                                      } else {
                                        Get.toNamed(Routes.digitalPoster);
                                      }
                                      break;
                                    case 3:
                                      Get.toNamed(Routes.digitVisitingCard);
                                      break;
                                    case 4:
                                      Get.toNamed(Routes.adsetHome);
                                      break;
                                    case 5:
                                      Get.toNamed(Routes.refer, arguments: {
                                        '/user': user,
                                      });
                                      break;
                                    default:
                                      debugPrint(
                                          "Item at index $value tapped!");
                                      break;
                                  }
                                },
                              ),
                            ),

                            // Expandable sections
                            ExpandableSection(
                              title: "helpSupport".tr,
                              icon: Icons.help_outline,
                              items: [
                                SubItem("helpCenter".tr, Icons.help,
                                    onTap: () =>
                                        Get.toNamed(Routes.supportCenter)),
                                SubItem("reportProblem".tr, Icons.report,
                                    onTap: () =>
                                        Get.toNamed(Routes.reportProblem)),
                              ],
                            ),
                            ExpandableSection(
                              title: "settingsPrivacy".tr,
                              icon: Icons.settings,
                              items: [
                                SubItem("appSettings".tr, Icons.language,
                                    onTap: () =>
                                        Get.toNamed(Routes.appSettings)),
                                SubItem("termsCondition".tr, Icons.lock_outline,
                                    onTap: () {
                                  Get.toNamed(Routes.policy, arguments: {
                                    '/url':
                                        "https://srankbazaar.com/terms&conditions?hide=true"
                                  });
                                }),
                                SubItem("privacyPolicy".tr,
                                    Icons.devices_other_outlined, onTap: () {
                                  Get.toNamed(Routes.policy, arguments: {
                                    '/url':
                                        "https://srankbazaar.com/privacyPolicy?hide=true"
                                  });
                                }),
                                SubItem("refundPolicy".tr,
                                    Icons.devices_other_outlined, onTap: () {
                                  Get.toNamed(Routes.policy, arguments: {
                                    '/url':
                                        "https://srankbazaar.com/cancellation&refund?hide=true"
                                  });
                                }),
                                SubItem("deleteAccount".tr, Icons.delete,
                                    onTap: () {
                                  _accountDelete(context);
                                }),
                              ],
                            ),

                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 12),
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: TextButton(
                                  onPressed: () {
                                    _logout(context);
                                  },
                                  child: Text(
                                    "logout".tr,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ));
  }

  void _accountDelete(context) {
    showConfirmationDialog(
        context: context, title: 'account_Deletion'.tr, message: accountDeletion);
  }

  void _logout(context) {
    showConfirmationDialog(
      title: 'logout'.tr,
      message: 'areYouSure?'.tr,
      confirmButtonText: 'logout'.tr,
      onConfirm: () async {
        UserRepository.doLogout();
        SrankBazaar.logout();
        await DBHelper.getInstance.clearDatabaseOnLogout();
        Phoenix.rebirth(context);
        Get.offAllNamed('/');
      },
      cancelButtonText: 'no'.tr,
      context: context,
    );
  }
}

Widget digitalInformation(BuildContext context, user) {
  return Padding(
    padding: const EdgeInsets.all(20.0),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
         Text(
          'lookingforDigitalPosterCreation?'.tr,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),

        // 🔹 Instruction Path
        RichText(
          textAlign: TextAlign.center,
          text:  TextSpan(
            style: TextStyle(color: Colors.black, fontSize: 16),
            children: [
              TextSpan(text: 'editProfilePath:\n'.tr),
              TextSpan(
                text: 'dashboard ➔ Account ➔ My-Profile ➔ Edit-Profile\n'.tr,
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

         Text(
          'click_on_Edit_Profile_Button'.tr,
          style: TextStyle(fontSize: 16),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),

        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: TextStyle(color: Colors.black, fontSize: 16),
            children: [
              TextSpan(
                  text: 'if_you_already_edited'.tr),
              TextSpan(
                text: 'make_Design'.tr,
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(text: 'button_to_Create_and_Share'.tr),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  Get.toNamed(Routes.myProfile, arguments: {
                    'userprofile': UserProfile(
                      profilePicture: user.profilePicture,
                      name: user.name,
                      email: user.email,
                      mobile: user.mobile,
                      occupation: user.occupation,
                      address: user.address,
                    )
                  });
                },
                icon: const Icon(Iconsax.edit, size: 20),
                label: Text('edit_Profile'.tr),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  Get.toNamed('/digitalPoster');
                },
                icon: const Icon(Iconsax.magicpen, size: 20),
                label: Text('make_Design'.tr),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
