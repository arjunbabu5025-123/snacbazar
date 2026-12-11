import 'dart:io';
import 'package:srankbazaar/Comptech.dart';
import 'package:srankbazaar/CustomHelperClass/UrlHelper.dart';
import 'package:srankbazaar/CustomWidget/CachedImage.dart';
import '../../../Config/number_validation.dart';
import '../../../Constant/ConstantString.dart';
import '../../../CustomHelperClass/CustomWidget.dart';
import '../../../CustomHelperClass/DecorationFuntion.dart';
import '../../../CustomWidget/AlertDialog.dart';
import '../../../CustomWidget/BottomSheets.dart';
import '../../../CustomWidget/CustomDivider.dart';
import '../../../core/config.dart';
import '../../AccountSetting/BackEnd/AccountProvider.dart';
import '../../../Model/Dynamic/BusinessImage.dart';
import '../../../Model/Dynamic/BusinessModel.dart';
import '../../../Model/Dynamic/Category.dart';
import '../../../Model/Dynamic/hoursModel.dart';
import '../../../RenderWidget/CustomRender.dart';
import '../../../StateManagement/AdressProvider.dart';
import '../../../StateManagement/BusinessSubCategory.dart';
import '../../../StateManagement/FilterProvider.dart';
import '../../../StateManagement/SelecetedPayment.dart';
import '../../../StateManagement/SelectedCategory.dart';
import '../../../StateManagement/SubCategory.dart';
import '../../../StateManagement/UpdateFlowChartProvider.dart';

class AddBusinessList extends StatefulWidget {
  const AddBusinessList({super.key});

  @override
  State<AddBusinessList> createState() => _AddBusinessListState();
}

class _AddBusinessListState extends State<AddBusinessList> {
  final progress = Progressbar();

  int? goto;
  BusinessModel? business;
  BusinessTiming? businessHour;
  List<BusinessImage>? businessImg;
  List<BusinessService>? businessServ;
  List<BusinessProduct>? businessPro;

  final FocusNode phoneFocus = FocusNode();
  final FocusNode otpFocus = FocusNode();
  final FocusNode tagLineFocus = FocusNode();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<UpdateFlowProvider>(context, listen: false);
      final categoryProvider =
          Provider.of<CategoryProvider>(context, listen: false);
      final SelectType =
          Provider.of<AddBusinessCategory>(context, listen: false);
      SelectType.unlockBusinessType();
      final args = Get.arguments ?? {};
      categoryProvider.setAddShow();
      provider.ClearVerification();
      if (args.containsKey('/data')) {
        provider.resetControllers();
        provider.goToStep(0);
        SelectType.lockToServiceProvider();
        provider.initializeDefaultBusinessHours();
        resetAllProviders(context);
        final selectedCategories = List.generate(
          1,
          (i) => CategoryModel(
            id: '147',
            categoryName: 'skilled-professional-services',
          ),
        );
        categoryProvider.setSelectedCategories(selectedCategories,
            addShow: false);
      }

      if (args.isEmpty) {
        provider.resetControllers();
        provider.goToStep(0);
        provider.initializeDefaultBusinessHours();
        resetAllProviders(context);
        return;
      }
      goto = args['/goto'];
      business = args['/business'];
      businessHour = args['/businessHour'];
      businessImg = args['/businessImg'];
      businessServ = args['/businessServ'];
      businessPro = args['/businessPro'];

      if (args.containsKey('/title')) {
        provider.setBusinessId(business!.businessId!);
        provider.setPageTitle(args['/title']);
        provider.goToStep(goto!);
      }

      if (business != null) {
        if (stringToBool(business!.emailVerifed)) {
          provider.verifyedEmail();
        }
        provider.businessNameController.text = business!.businessName ?? '';
        Provider.of<AddBusinessCategory>(context, listen: false)
            .setBusinessType(business!.businessType ?? '');
        provider.personNameController.text = business!.contactPersonName ?? '';
        provider.businessEmailController.text = business!.email ?? '';
        provider.businessPhoneController.text = business!.mobileNumber ?? '';
        provider.businesswhatAppController.text =
            business!.whatsappNumber ?? '';
        provider.pincodeController.text = business!.pincode ?? '';
        provider.stateController.text = business!.state ?? '';
        provider.cityController.text = business!.district ?? '';
        provider.houseNoController.text = business!.fullAddress ?? '';
        provider.roadNameController.text = business!.area ?? '';
        provider.estdController.text = business!.yearOfEstablishment ?? '';
        provider.tagLineController.text = business!.tagLine ?? '';
        provider.descController.text = business!.description ?? '';
        provider.webNameController.text = business!.website ?? '';

        final rawIds = business!.businessCategoryId!
            .split(',')
            .map((e) => e.trim())
            .toList();
        final rawNames = business!.businessCategoryName!
            .split(',')
            .map((e) => e.trim())
            .toList();

        final selectedCategories = List.generate(
          rawIds.length,
          (i) => CategoryModel(
            id: rawIds[i],
            categoryName: i < rawNames.length ? rawNames[i] : '',
          ),
        );
        categoryProvider.setSelectedCategories(selectedCategories);

        final idList = business!.businessSubCategoryId!
            .split(',')
            .map((e) => e.trim())
            .toList();
        final nameList = business!.businessSubCategoryName!
            .split(',')
            .map((e) => e.trim())
            .toList();

        final subCategoryProvider =
            Provider.of<SelectedSubCategoryProvider>(context, listen: false);
        Provider.of<SelectedSubCategoryProvider>(context, listen: false)
            .clearSelectedSubCategories();
        for (int i = 0; i < idList.length && i < nameList.length; i++) {
          final category = Category(
            id: idList[i],
            categoryName: nameList[i],
            categoryImage: '',
            parentCategory: '',
            haveChild: '',
            searchText: '',
            metaDescription: '',
            title: '',
            alt: '',
          );
          subCategoryProvider.addSubCategory(category);
        }
        final paymentModeProvider =
            Provider.of<PaymentModeProvider>(context, listen: false);
        if (business!.modePayment != null &&
            business!.modePayment!.isNotEmpty) {
          paymentModeProvider
              .setSelectedModesFromString(business!.modePayment!);
        }
      }
      if (businessHour != null) {
        provider.setBusinessTimingFromModel(businessHour!);
      }
    });
  }

  void resetAllProviders(BuildContext context) {
    Provider.of<PaymentModeProvider>(context, listen: false)
        .setSelectedModesFromString('COD');
    Provider.of<CategoryProvider>(context, listen: false).DeleteAll();
    Provider.of<SelectedSubCategoryProvider>(context, listen: false)
        .clearSelectedSubCategories();
    Provider.of<AddBusinessCategory>(context, listen: false)
        .setBusinessType('Select Business Type');
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UpdateFlowProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: CustomColor.backgroundBar,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop();
                          provider.removeBusinessId();
                        },
                        child:
                            SrankIcon(icon: Icons.arrow_back_ios_new_outlined)),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: SranKText(TxtName: provider.pageTitle!),
                    ),
                  ],
                ),
                SizedBox(
                  height: 10,
                ),
                // Step indicator
                if (false)
                  // ignore: dead_code
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize
                              .min, // Ensures the row doesn't take full width
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children:
                              List.generate(provider.steps.length - 1, (index) {
                            final color = index == provider.step
                                ? Colors.green.shade500
                                : (index < provider.step
                                    ? Colors.grey.shade900
                                    : Colors.black);
                            return GestureDetector(
                              onTap: () => provider.jumpToStep(index),
                              child: Padding(
                                padding: const EdgeInsets.only(right: 20),
                                child: SizedBox(
                                  width: 75,
                                  child: Column(
                                    children: [
                                      SranKText(
                                        TxtName: provider.steps[index],
                                        Txtfontweight: provider.step == index
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        Txtsize: 14,
                                        TxtColor: color,
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                if (false)
                  // ignore: dead_code
                  SizedBox(
                    height: 15,
                  ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SranKText(
                        TxtColor: Colors.green,
                        TxtName: addListBusinessMess[provider.step].tr,
                        textlength: 100,
                        Txtsize: 18,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: _buildStepContent(context, provider),
                  ),
                ),
              ],
            ),
          ),
          persistentFooterButtons: [
            backNextButtons(
              nextText: 'submit'.tr ?? provider.steps[provider.step + 1],
              backText:
                  provider.step == 0 ? "" : provider.steps[provider.step - 1],
              backShow: provider.step != 0,
              onBack: () {
                provider.previousStep();
              },
              onNext: () async {
                switch (provider.step) {
                  case 0:
                    _submitBusinessDetails(provider);
                    break;
                  case 1:
                    _SubmitOpeningHours(provider);
                    break;
                  case 2:
                    _SubmitUploadPhoto(provider);
                    break;
                  case 3:
                    _SubmitBusinessService(provider);
                    break;
                  default:
                    print("Invalid step");
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _submitBusinessDetails(UpdateFlowProvider provider) async {
    final provider = context.read<UpdateFlowProvider>();
    final categoryProvider = context.read<CategoryProvider>();
    final isSelectSubCategory =
        context.read<SelectedSubCategoryProvider>().selectedSubCategories;
    var isSelectedCategory = categoryProvider.selectedCategories;
    final subCategoryProvider = context.read<SubCategory>();
    bool isValid = provider.validateBusinessForm(!(business != null),
        categoryProvider, subCategoryProvider, isSelectSubCategory, true);
    final pay = Provider.of<PaymentModeProvider>(context, listen: false)
        .selectedModes; // Pass the CategoryProvider here
    Map<String, String> businessData = {
      "businessName": provider.businessNameController.text,
      "isSelectCategoryId":
          isSelectedCategory.map((e) => e.id.toString()).join(','),
      "isSelectCategoryName":
          isSelectedCategory.map((e) => e.categoryName).join(','),
      "isSelectSubCategoryId": isSelectSubCategory.map((e) => e.id).join(','),
      "isSelectSubCategoryName":
          isSelectSubCategory.map((e) => e.categoryName).join(','),
      "businessType":
          Provider.of<AddBusinessCategory>(context, listen: false).businessType,
      "personName": provider.personNameController.text,
      "phone": provider.businessPhoneController.text,
      "whatApps": provider.businesswhatAppController.text,
      "email": provider.businessEmailController.text,
      "email_verified": provider.emailVerified ? "1" : "0",
      "address": provider.houseNoController.text,
      "area": provider.roadNameController.text,
      "city": provider.cityController.text,
      "state": provider.stateController.text,
      "pinCode": provider.pincodeController.text,
      "tagLine": provider.tagLineController.text,
      "description": provider.descController.text,
      "establish": provider.estdController.text,
      "payments": formatModes(pay),
      "website": provider.webNameController.text
    };
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final categoryProvid =
        Provider.of<AddBusinessCategory>(context, listen: false);
    bool isVali = categoryProvid.validateBusinessType();
    if (isValid &&
        pay.isNotEmpty &&
        (provider.emailVerifiedLator || provider.emailVerified) &&
        isVali) {
      progress.show();
      String businessId =
          provider.businessId ?? 'BU_ID${Random().nextInt(999999)}';
      final response = await SrankBazaar.addBusinessList(
        provider,
        businessId,
        businessData,
        Provider.of<AddressProvider>(context, listen: false),
        userProvider.user!,
      );
      debugPrint(
          'addBusinessList result: status=${response?.statusCode} body=${response?.body}');

      final success = response != null && response.statusCode == 200;
      if (success) {
        if (provider.businessId == null || provider.businessId == '') {
          await provider.setBusinessId(businessId);
        }
        // provider.nextStep();
        userProvider.fetchBusinessList();
        progress.hide();
        showCustomSnackBar("Wow ", 'Details saved successfully!');
        if (business == null) {
          showConfirmationDialog(
              onConfirm: () {
                Get.until((route) => Get.currentRoute == '/business');
                Get.toNamed('/myBusiness');
              },
              context: context,
              title: dialogTitle.tr,
              message: dialogMessage.tr);
        } else {
          Get.until((route) => Get.currentRoute == '/business');
          Get.toNamed('/myBusiness');
        }
      } else {
        progress.hide();
        showCustomSnackBar(
          'Failed',
          'Business could not be created (${response?.statusCode ?? "No response"})',
          color: Colors.red.shade700,
        );
      }
    } else {
      progress.hide();
      showCustomSnackBar('Ohh No!', 'Please FillUp Required Fields',
          color: Colors.red.shade700);
    }
  }

  Future<void> _SubmitOpeningHours(UpdateFlowProvider provider) async {
    final days = [
      "Monday",
      "Tuesday",
      "Wednesday",
      "Thursday",
      "Friday",
      "Saturday",
      "Sunday",
    ];

    // helper to format in HH:mm
    String to24h(TimeOfDay t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

    final flags = <String>[];
    final openStrs = <String>[];
    final closeStrs = <String>[];

    for (var day in days) {
      final data = provider.businessHours[day]!;
      final isOpen = data['isOpen'] as bool;
      final ot = data['open'] as TimeOfDay?;
      final ct = data['close'] as TimeOfDay?;
      flags.add(isOpen ? 'Open' : 'Close');
      if (!isOpen || provider.timeMode == '24hours') {
        openStrs.add('');
        closeStrs.add('');
      } else {
        openStrs.add(ot != null ? to24h(ot) : '');
        closeStrs.add(ct != null ? to24h(ct) : '');
      }
    }

    final payload = <String, String>{
      "data_o_c": provider.timeMode == '24hours' ? "1" : "0",
      "business_id": provider.businessId!,
      'mon_open_close_twentyfour': flags[0],
      'tue_open_close_twenty': flags[1],
      'wed_open_close_twenty': flags[2],
      'thur_open_close_twenty': flags[3],
      'fri_open_close_twenty': flags[4],
      'sat_open_close_twenty': flags[5],
      'sun_open_close_twenty': flags[6],
      'mon_opentime': openStrs[0],
      'mon_closetime': closeStrs[0],
      'tue_opentime': openStrs[1],
      'tue_closetime': closeStrs[1],
      'web_opentime': openStrs[2], // fixed key
      'wed_closetime': closeStrs[2],
      'thur_opentime': openStrs[3],
      'thur_closetime': closeStrs[3],
      'fri_opentime': openStrs[4],
      'fri_closetime': closeStrs[4],
      'sat_opentime': openStrs[5],
      'sat_closetime': closeStrs[5],
      'sun_opentime': openStrs[6],
      'sun_closetime': closeStrs[6],
    };

    final response = await SrankBazaar.addBusinessTime(payload);
    final success = response != null && response.statusCode == 200;
    if (success) {
      // provider.nextStep();
      showCustomSnackBar('Wow!', 'Hours saved successfully!');
      Get.until((route) => Get.currentRoute == '/business');
      Get.toNamed('/myBusiness');
    }
  }

  Future<void> _SubmitUploadPhoto(UpdateFlowProvider provider) async {
    try {
      if (provider.selectedImages.isEmpty) {
        provider.nextStep();
        return;
      }
      progress.show();
      final res = await SrankBazaar.addBusinessImageUpload(provider);

      if (res != null && res.statusCode == 200) {
        // provider.nextStep();
        showCustomSnackBar('Wow!', 'Photos Upload Successfully successfully!');
        Get.until((route) => Get.currentRoute == '/business');
        Get.toNamed('/myBusiness');
      }
    } finally {
      progress.hide(); // 🔥 ONLY HERE
    }
  }

  Future<void> _SubmitBusinessService(UpdateFlowProvider provider) async {
    bool hasData = false;
    String snackMessage = "";

    // ======== CHECK SERVICES ========
    if (provider.selectedServices.isNotEmpty) {
      hasData = true;
      progress.show();
      final serviceResponse = await SrankBazaar.addBusinessServices(provider);
      progress.hide();

      if (serviceResponse?.statusCode == 200) {
        snackMessage = "services_updated".tr;
        Get.until((route) => Get.currentRoute == '/business');
        Get.toNamed('/myBusiness');
      } else {
        showCustomSnackBar("oops".tr, "failed_update_services".tr,
            color: Colors.red);
        return; // stop if services fail
      }
    }

    // ======== ADD PRODUCTS (IF ANY) ========
    if (provider.products.isNotEmpty) {
      hasData = true;
      progress.show();
      final productResponse = await SrankBazaar.addBusinessProduct(provider);
      progress.hide();

      if (productResponse != null && productResponse.statusCode == 200) {
        snackMessage = snackMessage.isEmpty
            ? "Products Updated"
            : "Services & Products Updated";
        Get.until((route) => Get.currentRoute == '/business');
        Get.toNamed('/myBusiness');
      } else {
        showCustomSnackBar("oops".tr, "Failed to save products",
            color: Colors.red);
        return; // stop if product save fails
      }
    }

    // ======== IF BOTH EMPTY ========
    if (!hasData) {
      snackMessage = "No services or products added";
    }

    // ======== SHOW MESSAGE AND CLOSE PAGE ========
    if (snackMessage.isNotEmpty) {
      Get.until((route) => Get.currentRoute == '/business');
      Get.toNamed('/myBusiness');
      showCustomSnackBar("Wow!", snackMessage);
    }

    provider.selectedServices.clear();
    provider.products.clear();
    provider.removeBusinessId();
    // Navigator.of(context).pop();
    Get.until((route) => Get.currentRoute == '/business');
    Get.toNamed('/myBusiness');
  }

  Widget _buildStepContent(BuildContext context, UpdateFlowProvider provider) {
    switch (provider.step) {
      case 0:
        return _BusinessInfo(context, provider);
      case 1:
        return _BusinessHours(context, provider);
      case 2:
        return _BusinessProfileUpload(context, provider);
      case 3:
        return _BusinessServices(context, provider);
      // case 4:
      //   return _BusinessProduct(context, provider);
      // case 5:
      //   return _buildSummaryStep(provider);
      default:
        return Center(child: Text("Invalid Step"));
    }
  }

  // ---------------------_Seteper Page
  Widget _BusinessInfo(
    BuildContext context,
    UpdateFlowProvider provider,
  ) {
    double textSize = 14;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SranKText(
              TxtName: 'add_business_name_required'.tr,
              Txtsize: textSize,
            ),
            FromTextField(
              controller: provider.businessNameController,
              hintText: "add_business_name".tr,
              prefixIcon: Icons.business_center_outlined,
              errorText: provider.fieldErrors['businessName'],
            ),

            SranKText(
              TxtName: 'select_business_type_required'.tr,
              Txtsize: textSize,
            ),
            SizedBox(
              height: 2,
            ),
            _buildBusinessTypeDropdown(),
            SizedBox(
              height: 10,
            ),
            SranKText(
              TxtName: 'select_category_required'.tr,
              Txtsize: textSize,
            ),
            SizedBox(
              height: 2,
            ),
            SelectCategoryWidget(
              controller: provider.businessCategoryController,
            ),
            SelectedSubCategory(),
            Visibility(
              visible: provider.fieldErrors['subCategory'] != null,
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0, top: 6),
                child: SranKText(
                  TxtName: provider.fieldErrors['subCategory'] ?? '',
                  Txtsize: 11,
                  Txtfontweight: FontWeight.normal,
                  textlength: 100,
                  TxtColor: Colors.red,
                ),
              ),
            ),
            SizedBox(
              height: 15,
            ),
            SranKText(
              TxtName: 'person_name_required'.tr,
              Txtsize: textSize,
            ),
            FromTextField(
              controller: provider.personNameController,
              hintText: "person_name".tr,
              prefixIcon: Icons.person_outline,
              errorText: provider.fieldErrors['personName'],
              keyboardType: TextInputType.name,
              autofillHints: const [AutofillHints.name],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SranKText(
                  TxtName: 'business_email_required'.tr,
                  Txtsize: textSize,
                ),
                Row(
                  children: [
                    Expanded(
                      child: FromTextField(
                        controller: provider.businessEmailController,
                        hintText: "business_email".tr,
                        prefixIcon: Icons.email_outlined,
                        errorText: provider.fieldErrors['email'],
                        keyboardType: TextInputType.emailAddress,
                        enabled: provider.emailTextVisible,
                        autofillHints: const [AutofillHints.email],
                      ),
                    ),
                    const SizedBox(width: 8),
                    provider.emailTextVisible
                        ? ElevatedButton.icon(
                            onPressed: () {
                              provider.showEmailVerificationField();
                              otpFocus.requestFocus();
                            },
                            icon: const Icon(Icons.verified_user,
                                size: 18, color: Colors.white),
                            label: Text(
                              'verify'.tr,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          )
                        : Icon(
                            provider.emailVerified
                                ? Icons.verified
                                : Icons.lock_clock,
                            color: provider.emailVerified
                                ? Colors.green
                                : Colors.orange,
                            size: 30,
                          ),
                  ],
                ),
                Consumer<UpdateFlowProvider>(
                  builder: (context, provider, child) {
                    if (!provider.emailVerificationVisible) {
                      return const SizedBox();
                    }

                    return Column(
                      children: [
                        Row(
                          children: [
                            const SizedBox(height: 8),
                            Expanded(
                              child: FromTextField(
                                focusNode: otpFocus,
                                controller: provider.emailOtpController,
                                hintText: "enter_OTP".tr,
                                prefixIcon: Icons.lock_outline,
                                errorText: provider.fieldErrors['otp'],
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(4),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: () {
                                provider.verifyEmailOtp(
                                  provider.emailOtpController.text.trim(),
                                );
                                print(provider.emailVerified);
                                if (provider.emailVerified) {
                                  phoneFocus.requestFocus();
                                }
                              },
                              icon: const Icon(
                                Icons.verified_user,
                                size: 18,
                                color: Colors.white,
                              ),
                              label: Text(
                                'validate'.tr,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              "otp_not_received".tr,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: () {
                                provider.verifyLaterOtp();
                                phoneFocus.requestFocus();
                              },
                              icon: const Icon(Icons.watch_later, size: 16),
                              label: Text(
                                "verify_later".tr,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor:
                                    CustomColor.primaryColor.shade700,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                )
              ],
            ),
            SranKText(
              TxtName: 'business_phone_required'.tr,
              Txtsize: textSize,
            ),
            FromTextField(
              focusNode: phoneFocus,
              controller: provider.businessPhoneController,
              hintText: "business_phone".tr,
              prefixIcon: Icons.phone_android_outlined,
              errorText: provider.fieldErrors['phone'],
              keyboardType: TextInputType.phone,
              inputFormatters: [
                PhoneNumberFormatter(), // <-- important
              ],
              autofillHints: const [AutofillHints.telephoneNumber],
            ),
            Row(
              children: [
                SranKText(
                  TxtName: 'business_whatsapp_required'.tr,
                  Txtsize: textSize,
                  textlength: 100,
                ),
                Checkbox(
                  value: provider.sameAsMobile,
                  onChanged: (value) {
                    provider.toggleSameAsMobile(value!);
                    if (value) {
                      provider.businesswhatAppController.text =
                          provider.businessPhoneController.text;
                    }
                  },
                ),
              ],
            ),

            FromTextField(
              controller: provider.businesswhatAppController,
              hintText: "business_whatsapp".tr,
              prefixIcon: FontAwesomeIcons.whatsapp.data,
              errorText: provider.fieldErrors['whatapp'],
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              inputFormatters: [
                PhoneNumberFormatter(), // <-- important
              ],
            ),
            SizedBox(
              height: 5,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SranKText(
                  TxtName: 'full_address_required'.tr,
                  Txtsize: textSize,
                ),
                SranKText(
                  TxtName: 'address_change_info'.tr,
                  Txtsize: 13,
                  TxtColor: Colors.orange.shade800,
                  textlength: 100,
                ),
              ],
            ),
            // -------------------
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width / 1.8,
                  child: Column(
                    children: [
                      FromTextField(
                        autofillHints: const [AutofillHints.postalCode],
                        controller: provider.pincodeController,
                        hintText: "pincode".tr,
                        prefixIcon: FontAwesomeIcons.mapPin.data,
                        errorText: provider.fieldErrors['pincode'],
                        keyboardType: TextInputType.number,
                        onChanged: (st) async {
                          if (st.length == 6) {
                            final result =
                                await SrankBazaar.getDistrictState(pinCode: st);
                            if (result != null) {
                              provider.stateController
                                  .setText('${result['state']}');
                              provider.cityController
                                  .setText('${result['district']}');
                            } else {
                              print('Failed to get district/state.');
                            }
                          }
                        },
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(6),
                          FilteringTextInputFormatter.allow(RegExp(r'.*')),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 8,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width / 2 - 65,
                  height: 45,
                  child: useMyLocationButton(onPressed: () {
                    Consumer<AddressProvider>(
                      builder: (context, home, child) {
                        return SranKText(
                          TxtName: home.placemark != null
                              ? "${home.placemark!.subLocality}, ${home.placemark!.locality}"
                              : "please_wait".tr,
                          Txtfontweight: FontWeight.w500,
                          Txtsize: 13,
                          TxtColor: Colors.black,
                          textlength: 40,
                        );
                      },
                    );
                    final place =
                        Provider.of<AddressProvider>(context, listen: false)
                            .placemark;
                    provider.pincodeController.setText('${place!.postalCode}');
                    provider.stateController
                        .setText('${place.administrativeArea}');
                    provider.cityController
                        .setText('${place.subAdministrativeArea}');
                    provider.roadNameController
                        .setText('${place.street},${place.locality}');
                  }),
                )
              ],
            ),
            Row(
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width / 2 - 25,
                  child: Column(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FromTextField(
                            controller: provider.stateController,
                            hintText: "state_required".tr,
                            errorText: provider.fieldErrors['state'],
                            autofillHints: const [AutofillHints.addressState],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 8,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width / 2 - 25,
                  child: Column(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FromTextField(
                            controller: provider.cityController,
                            hintText: "city_required".tr,
                            errorText: provider.fieldErrors['city'],
                            autofillHints: const [AutofillHints.addressCity],
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              ],
            ),
            FromTextField(
              controller: provider.houseNoController,
              hintText: "house_Required".tr,
              errorText: provider.fieldErrors['house'],
              autofillHints: const [AutofillHints.fullStreetAddress],
            ),
            FromTextField(
              controller: provider.roadNameController,
              hintText: "road_Required".tr,
              errorText: provider.fieldErrors['road'],
              autofillHints: const [AutofillHints.sublocality],
            ),
            SranKText(
              TxtName: 'established_required'.tr,
              Txtsize: textSize,
            ),
            FromTextField(
              enabled: false,
              controller: provider.estdController,
              hintText: "established".tr,
              prefixIcon: FontAwesomeIcons.hourglassStart.data,
              keyboardType: TextInputType.number,
              inputFormatters: [
                LengthLimitingTextInputFormatter(4),
                FilteringTextInputFormatter.digitsOnly,
              ],
            ).onTap(() {
              showYearPickerDialog(
                context: context,
                controller: provider.estdController,
                endYear: 2026, // only up to year 2026
              );
              tagLineFocus.requestFocus();
            }),
            SranKText(
              TxtName: 'tagline_required'.tr,
              Txtsize: textSize,
            ),
            FromTextField(
              focusNode: tagLineFocus,
              controller: provider.tagLineController,
              hintText: "tagline".tr,
              prefixIcon: FontAwesomeIcons.bullhorn.data,
              maxLines: 2,
            ),
            SranKText(
              TxtName: 'descriptions_required'.tr,
              Txtsize: textSize,
            ),
            FromTextField(
              controller: provider.descController,
              hintText: "descriptions".tr,
              prefixIcon: FontAwesomeIcons.fileAlt.data,
              errorText: provider.fieldErrors['description'],
              maxLines: provider.decSize,
            ),
            SranKText(
              TxtName: 'website_optional'.tr,
              Txtsize: textSize,
            ),
            FromTextField(
              controller: provider.webNameController,
              hintText: "website_placeholder".tr,
              prefixIcon: Icons.web,
              errorText: provider.fieldErrors['website'],
              maxLines: 1,
              autofillHints: const [AutofillHints.url],
            ),
            SranKText(
              TxtName: 'payment_mode_required'.tr,
              Txtsize: textSize,
              textlength: 100,
            ),
            SizedBox(
              height: 10,
            ),
            paymentModeGroupedSelector(context),

            Text(
              'upload_logo_optional'.tr,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => _pickLogo(context, provider),
              child: provider.logoImage == null
                  ? Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green),
                      ),
                      child: const Icon(Icons.add_a_photo,
                          color: Colors.green, size: 30),
                    )
                  : Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(provider.logoImage!.path),
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () => provider.removeLogo(),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close,
                                  color: Colors.white, size: 20),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 20),
            Text(
              'upload_brochure_optional'.tr,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => _pickBrochure(context, provider),
              child: provider.brochureFile == null
                  ? Container(
                      width: double.infinity,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green),
                      ),
                      child: Center(
                        child: Text(
                          'select_brochure'.tr,
                          style: TextStyle(
                              color: Colors.green, fontWeight: FontWeight.bold),
                        ),
                      ),
                    )
                  : Container(
                      width: double.infinity,
                      height: 60,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              provider.brochureFile!.path.split('/').last,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),
                            onPressed: () => provider.removeBrochure(),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ],
    );
  }

  Widget _BusinessHours(BuildContext context, UpdateFlowProvider provider) {
    final days = [
      "Monday",
      "Tuesday",
      "Wednesday",
      "Thursday",
      "Friday",
      "Saturday",
      "Sunday"
    ];

    String formatTime(TimeOfDay? time) {
      if (time == null) return '--:--';
      return time.format(context); // Format time as `HH:mm`
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: Text("custom_time".tr),
                selected: provider.timeMode == 'custom',
                selectedColor: Colors.green.shade300,
                onSelected: (_) => provider.setTimeMode('custom'),
                backgroundColor: Colors.green.shade50,
                labelStyle: TextStyle(
                  color: provider.timeMode == 'custom'
                      ? Colors.white
                      : Colors.green,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ChoiceChip(
                label: Text("24_hours".tr),
                selected: provider.timeMode == '24hours',
                selectedColor: Colors.green.shade300,
                onSelected: (_) => provider.setTimeMode('24hours'),
                backgroundColor: Colors.green.shade50,
                labelStyle: TextStyle(
                  color: provider.timeMode == '24hours'
                      ? Colors.white
                      : Colors.green,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        ...days.map((day) {
          final data = provider.businessHours[day]!;
          final isOpen = data["isOpen"] as bool;
          final openingTime = data["open"] as TimeOfDay?;
          final closingTime = data["close"] as TimeOfDay?;

          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              border: Border.all(color: Colors.green.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Day label + switch
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        day,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade800,
                        ),
                      ),
                    ),
                    Switch(
                      value: isOpen,
                      activeColor: Colors.green,
                      onChanged: (value) =>
                          provider.toggleDayStatus(day, value),
                    ),
                  ],
                ),

                // If open, show either custom pickers or 24-hour indicator
                if (isOpen) ...[
                  const SizedBox(height: 6),
                  if (provider.timeMode == '24hours')
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: Text(
                        'Open 24 Hours',
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    Row(
                      children: [
                        // Open time picker
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                _selectTime(context, day, "open", provider),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: Colors.green.shade400),
                              ),
                              child: Text(
                                "Open: ${formatTime(openingTime)}",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green.shade900,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Close time picker
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                _selectTime(context, day, "close", provider),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: Colors.green.shade400),
                              ),
                              child: Text(
                                "Close: ${formatTime(closingTime)}",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green.shade900,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ],
            ),
          );
        }),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _BusinessProfileUpload(
      BuildContext context, UpdateFlowProvider provider) {
    final existingImages = businessImg ?? []; // Handle null safely
    final totalImages = existingImages.length + provider.selectedImages.length;
    final canAddMore = totalImages < 5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'upload_photos_required'.tr,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),

        // Existing Images
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: existingImages.map((image) {
            return Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedImage(
                    imageUrl: image.businessImage,
                    width: 100,
                    height: 100,
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () {
                      businessImg!.remove(image);
                      setState(() {});
                    },
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close,
                          color: Colors.white, size: 20),
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),

        const SizedBox(height: 10),

        // Selected Images and Add Button
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ...provider.selectedImages.map((image) {
              return Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(image.path),
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: () => provider.removeImage(image),
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close,
                            color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              );
            }),

            // Add Image Button
            if (canAddMore)
              GestureDetector(
                onTap: () => _pickImage(context, provider),
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green),
                  ),
                  child: const Icon(Icons.add, color: Colors.green, size: 30),
                ),
              ),
          ],
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  Widget _BusinessServices(BuildContext context, UpdateFlowProvider provider) {
    final services = businessServ ?? [];
    final products = businessPro ?? [];

    return Stack(
      children: [
        /// =======================
        /// MAIN CONTENT
        /// =======================
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildServiceHeader(
                buttonText: provider.selectedServices.isEmpty
                    ? 'add_service'.tr
                    : 'add_more_services'.tr,
                onTap: () => _openServiceSheet(context, provider),
              ),

              if (provider.selectedServices.isNotEmpty)
                _buildServiceList(provider),

              const SizedBox(height: 12),

              if (services.isNotEmpty)
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: services.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final service = services[index];

                    return Container(
                      decoration: serviceItemDecoration,
                      child: ListTile(
                        leading: const Icon(Icons.work, color: Colors.green),
                        title: Text(
                          service.serviceName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: (service.servicePrice).isNotEmpty
                            ? Text('₹${service.servicePrice}')
                            : Text('no_fee'.tr),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            /// EDIT
                            IconButton(
                              icon: const Icon(Icons.edit,
                                  size: 20, color: Colors.green),
                              onPressed: () {
                                final nameCtrl = TextEditingController(
                                    text: service.serviceName);
                                final feeCtrl = TextEditingController(
                                    text: service.servicePrice);

                                onSheetShowContents(
                                  context,
                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'update_service'.tr,
                                          style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 16),
                                        SranKText(
                                            TxtName: 'service_name_required'.tr,
                                            Txtsize: 14),
                                        FromTextField(
                                          controller: nameCtrl,
                                          hintText: "service_name".tr,
                                          prefixIcon:
                                              FontAwesomeIcons.briefcase.data,
                                        ),
                                        const SizedBox(height: 14),
                                        SranKText(
                                            TxtName: 'service_fee_optional'.tr,
                                            Txtsize: 14),
                                        FromTextField(
                                          controller: feeCtrl,
                                          hintText: "service_fee".tr,
                                          keyboardType: TextInputType.number,
                                          prefixIcon: FontAwesomeIcons.tag.data,
                                        ),
                                        const SizedBox(height: 24),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: OutlinedButton(
                                                onPressed: () =>
                                                    Navigator.pop(context),
                                                child: Text('cancel'.tr),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: SrankButton(
                                                  text: 'update'.tr,
                                                  onPressed: () async {
                                                    bool success =
                                                        await SrankBazaar
                                                            .editBusinessService(
                                                      serviceId:
                                                          service.serviceId,
                                                      serviceName:
                                                          nameCtrl.text.trim(),
                                                      servicePrice:
                                                          feeCtrl.text.trim(),
                                                    );

                                                    if (success) {
                                                      // 🔥 LIST UPDATE
                                                      businessServ![index]
                                                              .serviceName =
                                                          nameCtrl.text.trim();
                                                      businessServ![index]
                                                              .servicePrice =
                                                          feeCtrl.text.trim();
                                                      setState(() {
                                                        Get.back(
                                                            result:
                                                                businessServ);
                                                      });
                                                      // 🔥 UPDATED LIST RETURN

                                                      showCustomSnackBar(
                                                        'success'.tr,
                                                        'service_updated_success'
                                                            .tr,
                                                        color: Colors.green,
                                                      );
                                                    }
                                                  }),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),

                            /// DELETE
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  size: 20, color: Colors.red),
                              onPressed: () {
                                UrlHelper.confirmAndRun(
                                  customAsset: 'assets/warning-pop-up.webp',
                                  context: context,
                                  action: () async {
                                    bool success =
                                        await SrankBazaar.deleteService(
                                            service.serviceId);
                                    if (success) {
                                      setState(() {
                                        businessServ!.removeAt(
                                            index); // remove from list
                                      });
                                      showCustomSnackBar(
                                        'success'.tr,
                                        'service_deleted_success'.tr,
                                        color: Colors.green,
                                      );
                                    } else {
                                      showCustomSnackBar(
                                        'error'.tr,
                                        'failed_delete_service'.tr,
                                        color: Colors.red,
                                      );
                                    }
                                  },
                                  title: "delete_service".tr, // Dialog title
                                  message: "delete_service_confirm"
                                      .tr, // Dialog message
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

              const SizedBox(height: 30),
              const Divider(),
              const SizedBox(height: 25),

              /// =======================
              /// PRODUCTS HEADER
              /// =======================
              buildServiceHeader(
                title: 'products'.tr,
                subtitle: 'add_products_info'.tr,
                buttonText: provider.products.isEmpty
                    ? 'add_product'.tr
                    : 'add_more_products'.tr,
                onTap: () => _openProductSheet(context, provider),
              ),

              if (provider.products.isNotEmpty) _buildProductList(provider),

              const SizedBox(height: 12),

              /// =======================
              /// SERVER PRODUCTS
              /// =======================
              if (products.isNotEmpty)
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final product = products[index];

                    return Container(
                      decoration: serviceItemDecoration,
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: (product.productImage).startsWith('http')
                              ? Image.network(
                                  product.productImage,
                                  width: 45,
                                  height: 45,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      _imagePlaceholder(),
                                )
                              : Image.file(
                                  File(product.productImage),
                                  width: 45,
                                  height: 45,
                                  fit: BoxFit.cover,
                                ),
                        ),
                        title: Text(
                          product.productName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '₹${product.productMrp ?? ''}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                                icon: const Icon(Icons.edit,
                                    color: Colors.green, size: 20),
                                onPressed: () {
                                  TextEditingController productName =
                                      TextEditingController(
                                          text: product.productName);
                                  TextEditingController productDesc =
                                      TextEditingController(
                                          text: product.productDesc);
                                  TextEditingController productMrp =
                                      TextEditingController(
                                          text: product.productMrp);
                                  TextEditingController productDiscount =
                                      TextEditingController(
                                          text: product.productDiscount);

                                  File?
                                      selectedImageFile; // user-selected image

                                  onSheetShowContents(
                                    context,
                                    StatefulBuilder(
                                      builder: (context, setModalState) =>
                                          Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: SingleChildScrollView(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'update_product'.tr,
                                                style: TextStyle(
                                                    fontSize: 18,
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                              const SizedBox(height: 16),
                                              SranKText(
                                                  TxtName:
                                                      'product_name_required'
                                                          .tr,
                                                  Txtsize: 14),
                                              FromTextField(
                                                controller: productName,
                                                hintText: "product_name".tr,
                                                prefixIcon: FontAwesomeIcons
                                                    .briefcase.data,
                                              ),
                                              SranKText(
                                                  TxtName: 'description'.tr,
                                                  Txtsize: 14),
                                              FromTextField(
                                                controller: productDesc,
                                                hintText: "description".tr,
                                                prefixIcon: FontAwesomeIcons
                                                    .alignLeft.data,
                                              ),
                                              SranKText(
                                                  TxtName: 'price'.tr,
                                                  Txtsize: 14),
                                              FromTextField(
                                                controller: productMrp,
                                                hintText: "price".tr,
                                                keyboardType:
                                                    TextInputType.number,
                                              ),
                                              SranKText(
                                                  TxtName:
                                                      'discount_percent'.tr,
                                                  Txtsize: 14),
                                              FromTextField(
                                                inputFormatters: [
                                                  LengthLimitingTextInputFormatter(
                                                      2),
                                                  FilteringTextInputFormatter
                                                      .digitsOnly,
                                                ],
                                                controller: productDiscount,
                                                keyboardType:
                                                    TextInputType.number,
                                                hintText: 'discount'.tr,
                                              ),
                                              SranKText(
                                                  TxtName:
                                                      'product_image_required'
                                                          .tr,
                                                  Txtsize: 14),
                                              const SizedBox(height: 6),
                                              Stack(
                                                children: [
                                                  Container(
                                                    width: 100,
                                                    height: 100,
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                      border: Border.all(
                                                          color: Colors.green),
                                                      image: DecorationImage(
                                                        image:
                                                            getImageProviderFromString(
                                                          selectedImageFile
                                                                  ?.path ??
                                                              product
                                                                  .productImage,
                                                        ),
                                                        fit: BoxFit.cover,
                                                      ),
                                                    ),
                                                    child: (selectedImageFile ==
                                                                null &&
                                                            (product
                                                                .productImage
                                                                .isEmpty))
                                                        ? const Icon(
                                                            Icons.add_a_photo,
                                                            color: Colors.green,
                                                            size: 30)
                                                        : null,
                                                  ),
                                                  Positioned(
                                                    top: 0,
                                                    right: 0,
                                                    child: Material(
                                                      color: Colors.transparent,
                                                      child: InkWell(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12),
                                                        onTap: () async {
                                                          final pickedFile =
                                                              await ImagePicker().pickImage(
                                                                  source:
                                                                      ImageSource
                                                                          .gallery,
                                                                  imageQuality:
                                                                      70);
                                                          if (pickedFile !=
                                                              null) {
                                                            setModalState(() {
                                                              selectedImageFile =
                                                                  File(pickedFile
                                                                      .path);
                                                            });
                                                          }
                                                        },
                                                        child: Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(6),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Colors.white,
                                                            shape:
                                                                BoxShape.circle,
                                                            border: Border.all(
                                                                color: Colors
                                                                    .green),
                                                          ),
                                                          child: const Icon(
                                                              Icons.edit,
                                                              size: 18,
                                                              color:
                                                                  Colors.green),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 24),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: OutlinedButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                              context),
                                                      child: Text('cancel'.tr),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: SrankButton(
                                                      text: 'update'.tr,
                                                      onPressed: () async {
                                                        // 🔹 First call API
                                                        bool success =
                                                            await SrankBazaar
                                                                .editBusinessProduct(
                                                          productId:
                                                              product.productId,
                                                          productName:
                                                              productName.text
                                                                  .trim(),
                                                          productDesc:
                                                              productDesc.text
                                                                  .trim(),
                                                          productMrp:
                                                              double.tryParse(
                                                                      productMrp
                                                                          .text
                                                                          .trim()) ??
                                                                  0,
                                                          productDiscount:
                                                              double.tryParse(
                                                                      productDiscount
                                                                          .text
                                                                          .trim()) ??
                                                                  0,
                                                          productDprice: ((double.tryParse(
                                                                      productMrp
                                                                          .text
                                                                          .trim()) ??
                                                                  0) *
                                                              (1 -
                                                                  ((double.tryParse(productDiscount
                                                                              .text
                                                                              .trim()) ??
                                                                          0) /
                                                                      100))),
                                                          productQuantity:
                                                              int.parse(product
                                                                  .productQuantity
                                                                  .trim()),
                                                          productImage:
                                                              selectedImageFile,
                                                          imageUpdate:
                                                              selectedImageFile !=
                                                                      null
                                                                  ? 1
                                                                  : 0,
                                                        );

                                                        // 🔹 Update local only if API succeeds
                                                        if (success) {
                                                          businessPro![index]
                                                                  .productName =
                                                              productName.text
                                                                  .trim();
                                                          businessPro![index]
                                                                  .productDesc =
                                                              productDesc.text
                                                                  .trim();
                                                          businessPro![index]
                                                                  .productMrp =
                                                              productMrp.text
                                                                  .trim();
                                                          businessPro![index]
                                                                  .productDiscount =
                                                              productDiscount
                                                                  .text
                                                                  .trim();
                                                          if (selectedImageFile !=
                                                              null) {
                                                            businessPro![index]
                                                                    .productImage =
                                                                selectedImageFile!
                                                                    .path;
                                                          }

                                                          setState(() {
                                                            Get.back(
                                                                result:
                                                                    businessPro);
                                                          });

                                                          showCustomSnackBar(
                                                              'success'.tr,
                                                              'product_updated_success'
                                                                  .tr,
                                                              color:
                                                                  Colors.green);
                                                        } else {
                                                          showCustomSnackBar(
                                                              'error'.tr,
                                                              'Failed to update product'
                                                                  .tr,
                                                              color:
                                                                  Colors.red);
                                                        }
                                                      },
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 12),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.red, size: 20),
                              onPressed: () {
                                UrlHelper.confirmAndRun(
                                  customAsset: 'assets/warning-pop-up.webp',
                                  context: context,
                                  action: () async {
                                    bool success =
                                        await SrankBazaar.deleteProduct(
                                            product.productId);
                                    if (success) {
                                      setState(() {
                                        businessPro!.removeAt(
                                            index); // remove from list
                                      });
                                      showCustomSnackBar(
                                        'success'.tr,
                                        'product_deleted_success'.tr,
                                        color: Colors.green,
                                      );
                                    } else {
                                      showCustomSnackBar(
                                        'error'.tr,
                                        'failed_delete_product'.tr,
                                        color: Colors.red,
                                      );
                                    }
                                  },
                                  title: "delete_product".tr, // Dialog title
                                  message: "delete_product_confirm"
                                      .tr, // Dialog message
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ],
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 45,
      height: 45,
      color: Colors.grey.shade200,
      child: const Icon(Icons.image, color: Colors.grey),
    );
  }

  void _openServiceSheet(BuildContext context, UpdateFlowProvider provider) {
    onSheetShowContents(
      context,
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Header
            Text(
              'add_service'.tr,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            /// Service Name
            SranKText(TxtName: 'service_name_required'.tr, Txtsize: 14),
            FromTextField(
              controller: provider.businessServicesController,
              hintText: "service_name".tr,
              prefixIcon: FontAwesomeIcons.briefcase.data,
            ),

            const SizedBox(height: 14),

            /// Service Fee
            SranKText(TxtName: 'service_fee_optional'.tr, Txtsize: 14),
            FromTextField(
              controller: provider.businessFeeController,
              hintText: "service_fee".tr,
              prefixIcon: FontAwesomeIcons.tag.data,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 24),

            /// Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('cancel'.tr),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SrankButton(
                    text: 'add'.tr,
                    onPressed: () {
                      final name =
                          provider.businessServicesController.text.trim();
                      final fee = provider.businessFeeController.text.trim();

                      if (name.isEmpty) {
                        showCustomSnackBar(
                          'ohh_no'.tr,
                          'service_name_required_error'.tr,
                          color: Colors.red,
                        );
                        return;
                      }

                      provider.addService(
                        serviceName: name,
                        serviceFee: fee,
                      );

                      provider.businessServicesController.clear();
                      provider.businessFeeController.clear();

                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _openProductSheet(BuildContext context, UpdateFlowProvider provider) {
    onSheetShowContents(
      context,
      Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'add_product'.tr,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              SranKText(TxtName: 'product_name_required'.tr, Txtsize: 14),
              FromTextField(
                controller: provider.businessProductNameController,
                hintText: "product_name".tr,
                prefixIcon: FontAwesomeIcons.briefcase.data,
              ),
              SranKText(TxtName: 'description'.tr, Txtsize: 14),
              FromTextField(
                controller: provider.businessProductDescController,
                hintText: "description".tr,
                prefixIcon: FontAwesomeIcons.alignLeft.data,
              ),
              SranKText(TxtName: 'price'.tr, Txtsize: 14),
              FromTextField(
                controller: provider.businessProductFeeController,
                hintText: "price".tr,
                keyboardType: TextInputType.number,
              ),
              SranKText(TxtName: 'discount_percent'.tr, Txtsize: 14),
              FromTextField(
                inputFormatters: [
                  LengthLimitingTextInputFormatter(2),
                  FilteringTextInputFormatter.digitsOnly,
                ],
                controller: provider.businessProductDiscountController,
                keyboardType: TextInputType.number,
                hintText: 'discount'.tr,
              ),
              SranKText(TxtName: 'product_image_required'.tr, Txtsize: 14),
              Consumer<UpdateFlowProvider>(
                builder: (context, provider, _) {
                  return GestureDetector(
                    onTap: () async =>
                        await _pickProductImage(context, provider),
                    child: provider.productImage == null
                        ? Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.green),
                            ),
                            child: const Icon(Icons.add_a_photo,
                                color: Colors.green, size: 30),
                          )
                        : Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  File(provider.productImage!.path),
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: provider.removesetProductImage,
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close,
                                        color: Colors.white, size: 20),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  );
                },
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('cancel'.tr),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SrankButton(
                      text: 'add'.tr,
                      onPressed: () {
                        if (provider.businessProductNameController.text
                                .trim()
                                .isEmpty ||
                            provider.productImage == null) {
                          showCustomSnackBar(
                            'oh_no'.tr,
                            'productNameImageRequired'.tr,
                            color: Colors.red,
                          );
                          return;
                        }

                        provider.addProduct(
                          productName:
                              provider.businessProductNameController.text,
                          productDescription:
                              provider.businessProductDescController.text,
                          productPrice:
                              provider.businessProductFeeController.text,
                          productDiscount:
                              provider.businessProductDiscountController.text,
                          productImagePath: provider.productImage!.path,
                        );

                        provider.removesetProductImage();
                        provider.businessProductNameController.clear();
                        provider.businessProductDescController.clear();
                        provider.businessProductFeeController.clear();
                        provider.businessProductDiscountController.clear();

                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickProductImage(
      BuildContext context, UpdateFlowProvider provider) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile =
          await picker.pickImage(source: ImageSource.gallery);

      if (pickedFile != null) {
        final CroppedFile? croppedFile = await ImageCropper().cropImage(
          sourcePath: pickedFile.path,
          aspectRatio: const CropAspectRatio(
              ratioX: 1, ratioY: 1), // You can adjust to 4/3 if needed
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'cropLogo'.tr,
              toolbarColor: Colors.green,
              toolbarWidgetColor: Colors.white,
              activeControlsWidgetColor: Colors.green,
              initAspectRatio: CropAspectRatioPreset.original,
              lockAspectRatio: false,
            ),
            IOSUiSettings(
              title: 'cropLogo'.tr,
              aspectRatioLockEnabled: false,
            ),
          ],
        );

        if (croppedFile != null) {
          provider.setProductImage(
              XFile(croppedFile.path)); // Pass cropped image to provider
        }
      }
    } catch (e) {
      print('Error picking logo: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('imagePickCropFailed'.tr)),
      );
    }
  }

  Widget _buildServiceList(UpdateFlowProvider provider) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.selectedServices.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final service = provider.selectedServices[index];
        return Container(
          decoration: serviceItemDecoration,
          child: ListTile(
            leading: const Icon(Icons.work, color: Colors.green),
            title: Text(service['name'] ?? '',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: service['fee']?.isNotEmpty == true
                ? Text('₹${service['fee']}')
                : Text('no_fee'.tr),
            trailing: IconButton(
              icon: const Icon(Icons.close, color: Colors.red),
              onPressed: () => provider.removeService(service['name'] ?? ''),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProductList(UpdateFlowProvider provider) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.products.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final product = provider.products[index];
        return Container(
          decoration: serviceItemDecoration,
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(product['image']),
                width: 45,
                height: 45,
                fit: BoxFit.cover,
              ),
            ),
            title: Text(product['name'] ?? '',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
              '₹${product['price']}  •  ${product['discount']}% off',
              style: const TextStyle(fontSize: 12),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.close, color: Colors.red),
              onPressed: () => provider.removeProduct(index),
            ),
          ),
        );
      },
    );
  }

  Widget paymentModeGroupedSelector(BuildContext context) {
    final provider = Provider.of<PaymentModeProvider>(context);

    Widget buildGroup(String title, List<String> items,
        {bool showSelectAll = false}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.bold)),
              if (showSelectAll)
                TextButton(
                  onPressed: () => provider.toggleGroup(items),
                  child: Text(
                    provider.isGroupSelected(items)
                        ? "unselectAll".tr
                        : "selectAll".tr,
                    style:
                        TextStyle(color: Colors.green.shade500, fontSize: 11),
                  ),
                ),
            ],
          ),
          ...items.map((mode) {
            final isSelected = provider.isSelected(mode);
            return ListTile(
              title: Text(mode, style: const TextStyle(fontSize: 12)),
              trailing: isSelected
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : Icon(Icons.circle_outlined),
              onTap: () => provider.toggleMode(mode),
            );
          }),
          const CustomDivider(),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.all(4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildGroup("💵Cash", provider.cash),
          Row(
            children: [
              SizedBox(
                width: 140,
                child: buildGroup("🏦UPI", provider.upi, showSelectAll: true),
              ),
              const SizedBox(width: 15),
              SizedBox(
                width: 160,
                child: buildGroup("💳Online", provider.online,
                    showSelectAll: true),
              ),
            ],
          ),

          // ← Add this error message
          if (provider.selectedModes.isEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 4),
              child: Text(
                'selectPaymentMode'.tr,
                style: TextStyle(color: Colors.red.shade700, fontSize: 11),
              ),
            ),
        ],
      ),
    );
  }

  Widget useMyLocationButton({required VoidCallback onPressed}) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: Colors.blueAccent,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: EdgeInsets.symmetric(horizontal: 4),
      ),
      icon: Icon(Icons.my_location, size: 18),
      label: Text(
        "useLocation".tr,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildBusinessTypeDropdown() {
    return Consumer<AddBusinessCategory>(
      builder: (context, categoryProvider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IgnorePointer(
              ignoring: categoryProvider
                  .isLockedToServiceProvider, // 👈 Disable interaction if locked
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.transparent,
                  ),
                ),
                height: 50,
                width: double.infinity,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelStyle: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    border: InputBorder.none,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: categoryProvider.businessType,
                      isExpanded: true,
                      isDense: true,
                      items: categoryProvider.businessTypeList.map((item) {
                        return DropdownMenuItem<String>(
                          value: item['value'],
                          child: Text(item['title']!),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        if (newValue != null) {
                          categoryProvider.setBusinessType(newValue);
                        }
                      },
                    ),
                  ),
                ),
              ),
            ),
            if (categoryProvider.errorText != null)
              Padding(
                padding: const EdgeInsets.only(left: 8.0, top: 4),
                child: Text(
                  categoryProvider.errorText!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _selectTime(BuildContext context, String day, String type,
      UpdateFlowProvider provider) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: Colors.green,
            colorScheme: ColorScheme.light(primary: Colors.green),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      provider.updateBusinessHour(day, type, picked);
    }
  }

  Future<void> _pickImage(
      BuildContext context, UpdateFlowProvider provider) async {
    final ImagePicker picker = ImagePicker();

    try {
      final XFile? pickedFile =
          await picker.pickImage(source: ImageSource.gallery);

      if (pickedFile != null) {
        final CroppedFile? croppedFile = await ImageCropper().cropImage(
          sourcePath: pickedFile.path,
          aspectRatio: const CropAspectRatio(
              ratioX: 1, ratioY: 1), // Square crop example
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'cropImage'.tr,
              toolbarColor: Colors.green,
              toolbarWidgetColor: Colors.white,
              activeControlsWidgetColor: Colors.green,
              initAspectRatio: CropAspectRatioPreset.original,
              lockAspectRatio: false,
            ),
            IOSUiSettings(
              title: 'cropImage'.tr,
              aspectRatioLockEnabled: false,
            ),
          ],
        );

        if (croppedFile != null) {
          provider.addImage(
              XFile(croppedFile.path)); // Add cropped image to your provider
        }
      }
    } catch (e) {
      print("Image pick/crop error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('imagePickCropFailed'.tr)),
      );
    }
  }

  Future<void> _pickLogo(
      BuildContext context, UpdateFlowProvider provider) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile =
          await picker.pickImage(source: ImageSource.gallery);

      if (pickedFile != null) {
        final CroppedFile? croppedFile = await ImageCropper().cropImage(
          sourcePath: pickedFile.path,
          aspectRatio:
              const CropAspectRatio(ratioX: 1, ratioY: 1), // Square cropping
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'cropLogo'.tr,
              toolbarColor: Colors.green,
              toolbarWidgetColor: Colors.white,
              activeControlsWidgetColor: Colors.green,
              initAspectRatio: CropAspectRatioPreset.original,
              lockAspectRatio: false,
            ),
            IOSUiSettings(
              title: 'cropLogo'.tr,
              aspectRatioLockEnabled: false,
            ),
          ],
        );

        if (croppedFile != null) {
          provider.setLogo(XFile(croppedFile.path));
        }
      }
    } catch (e) {
      print('Error picking logo: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('logoPickCropFailed'.tr)),
      );
    }
  }

  Future<void> _pickBrochure(
      BuildContext context, UpdateFlowProvider provider) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'png', 'jpg'],
      );

      if (result != null && result.files.isNotEmpty) {
        final pickedFile = XFile(result.files.single.path!);
        provider.setBrochure(pickedFile);
      }
    } catch (e) {
      print('Error picking brochure: $e');
    }
  }
}
