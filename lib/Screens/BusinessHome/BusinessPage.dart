import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../../CustomHelperClass/CustomWidget.dart';
import '../../CustomHelperClass/DecorationFuntion.dart';
import '../../CustomWidget/AlertDialog.dart';
import '../../CustomWidget/BottomSheets.dart';
import '../../Model/Static/MenuItems.dart';
import '../../Route/RoutesNames.dart';
import '../../UserRepository.dart';
import '../AccountSetting/BackEnd/AccountProvider.dart';
import '../AccountSetting/FrontEnd/MenuGridSection.dart';
import 'MyBusiness/Constant/ConstantSrting.dart';

class Business extends StatelessWidget {
  const Business({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final shouldSkip = userProvider.businessList.isEmpty;
    final hasApproved = userProvider.businessList.any(
      (element) => element.status?.toLowerCase() == 'approved',
    );
    List<MenuItem> filteredList;
    if (shouldSkip && buisenessList.length > 2) {
      filteredList = buisenessList.sublist(1, buisenessList.length - 1);
    } else if (hasApproved) {
      filteredList = buisenessList;
    } else if (buisenessList.length > 1) {
      filteredList = buisenessList.sublist(0, buisenessList.length - 1);
    } else {
      filteredList = buisenessList;
    }
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text(
          'My Business',
          style: subSectionTitleText(theme),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: MenuGridSection(
            crossAxis: 1,
            items: filteredList,
            user: userProvider.user!,
            onTap: (int value) {
              if (filteredList.length == 1) {
                showConfirmationDialog(
                  title: 'businessLocationConfirmation'.tr,
                  message: 'areYouBusinessLocation'.tr,
                  confirmButtonText: 'Continue',
                  onConfirm: () {
                    Navigator.of(context).pop();
                    Get.toNamed('/addBusinessDetails');
                  },
                  cancelButtonText: 'back',
                  onCancel: () {
                    Navigator.of(context).pop();
                    showConfirmationDialog(
                        context: context,
                        title: 'businessLocationConfirmation'.tr,
                        message: 'pleaseMoveYouFreeBusinessListing'.tr);
                  },
                  context: context,
                );
              } else {
                _businessHandle(value, context);
              }
            },
          ),
        ),
      ),
    );
  }

  Future<void> _businessHandle(int index, context) async {
    switch (index) {
      case 0:
        Get.toNamed('/myBusiness');
        break;
      case 1:
        if (UserRepository.getSUID() == null) {
          Get.toNamed(Routes.login);
          return;
        }
        onSheetShowContents(
            context,
            addBusinessInform(
                context: context,
                heading: 'Are you at business location?',
                about: 'areYouBusinessLocation',
                image: 'assets/lottie/LocationStore.json'));

        // showConfirmationDialog(
        //   title: 'businessLocationConfirmation'.tr,
        //   message: 'areYouBusinessLocation'.tr,
        //   confirmButtonText: 'Continue',
        //   onConfirm: () {
        //     Navigator.of(context).pop();
        //     Get.toNamed('/addBusinessDetails');
        //   },
        //   cancelButtonText: 'back',
        //   onCancel: () {
        //     Navigator.of(context).pop();
        //     showConfirmationDialog(context: context, title:'businessLocationConfirmation'.tr, message: 'pleaseMoveYouFreeBusinessListing'.tr);
        //   },
        //   context: context,
        // );
        break;
      case 2:
        Get.toNamed('/businessCertificate');
        break;
      default:
        ("Item at index $index tapped!");
        break;
    }
  }
}
