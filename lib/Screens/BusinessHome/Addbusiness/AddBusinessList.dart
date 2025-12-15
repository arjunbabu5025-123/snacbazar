import 'dart:io';
import 'package:srankbazaar/Comptech.dart';
import 'package:srankbazaar/CustomWidget/CachedImage.dart';
import '../../../CustomHelperClass/CustomWidget.dart';
import '../../../CustomHelperClass/DecorationFuntion.dart';
import '../../../CustomWidget/BottomSheets.dart';
import '../../../CustomWidget/CustomDivider.dart';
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
        provider.verifyedEmail();
        provider.businessNameController.text = business!.businessName ?? '';
        Provider.of<AddBusinessCategory>(context, listen: false).setBusinessType(business!.businessType ?? '');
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
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize
                            .min, // Ensures the row doesn't take full width
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: List.generate(provider.steps.length, (index) {
                          final color = index == provider.step
                              ? Colors.blueAccent
                              : (index < provider.step
                                  ? Colors.green.shade500
                                  : Colors.black);
                          return GestureDetector(
                            onTap: () => provider.jumpToStep(index),
                            child: Padding(
                              padding: const EdgeInsets.only(right: 20),
                              child: Container(
                                width: 55,
                                child: Column(
                                  children: [
                                    SranKText(
                                      TxtName: provider.steps[index],
                                      Txtfontweight: provider.step == index
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      Txtsize: 12,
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
                        TxtName: addListBusinessMess[provider.step],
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
        );
      },
    );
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
              TxtName: 'Add Business Name*',
              Txtsize: textSize,
            ),
            FromTextField(
              controller: provider.businessNameController,
              hintText: "Add Business Name",
              prefixIcon: Icons.business_center_outlined,
              errorText: provider.fieldErrors['businessName'],
            ),

            SranKText(
              TxtName: 'Select Business Type*',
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
              TxtName: 'Select Category*',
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
              TxtName: 'Person Name*',
              Txtsize: textSize,
            ),
            FromTextField(
              controller: provider.personNameController,
              hintText: "Person Name",
              prefixIcon: Icons.person_outline,
              errorText: provider.fieldErrors['personName'],
              keyboardType: TextInputType.name,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SranKText(
                  TxtName: 'Business Email*',
                  Txtsize: textSize,
                ),
                Row(
                  children: [
                    Expanded(
                      child: FromTextField(
                        controller: provider.businessEmailController,
                        hintText: "Business Email",
                        prefixIcon: Icons.email_outlined,
                        errorText: provider.fieldErrors['email'],
                        keyboardType: TextInputType.emailAddress,
                        enabled: provider.emailTextVisible,
                      ),
                    ),
                    const SizedBox(width: 8),
                    provider.emailTextVisible
                        ? ElevatedButton.icon(
                            onPressed: () {
                              provider.showEmailVerificationField();
                            },
                            icon: const Icon(Icons.verified_user,
                                size: 18, color: Colors.white),
                            label: const Text(
                              'Verify',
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

                if (provider.emailVerificationVisible)
                  Row(
                    children: [
                      const SizedBox(height: 8),
                      Expanded(
                        child: FromTextField(
                          controller: provider.emailOtpController,
                          hintText: "Enter Otp",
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
                              provider.emailOtpController.text.trim());
                        },
                        icon: const Icon(Icons.verified_user,
                            size: 18, color: Colors.white),
                        label: const Text(
                          'Validate',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            SranKText(
              TxtName: 'Business Phone*',
              Txtsize: textSize,
            ),
            FromTextField(
              controller: provider.businessPhoneController,
              hintText: "Business Phone",
              prefixIcon: Icons.phone_android_outlined,
              errorText: provider.fieldErrors['phone'],
              keyboardType: TextInputType.phone,
              inputFormatters: [
                LengthLimitingTextInputFormatter(10),
                FilteringTextInputFormatter.digitsOnly,
              ],
            ),
            Row(
              children: [
                SranKText(
                  TxtName: 'Business Whatapp* (Same as)',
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
              hintText: "Business Whatapp",
              prefixIcon: FontAwesomeIcons.whatsapp,
              errorText: provider.fieldErrors['whatapp'],
              keyboardType: TextInputType.phone,
              inputFormatters: [
                LengthLimitingTextInputFormatter(10),
                FilteringTextInputFormatter.digitsOnly,
              ],
            ),
            SizedBox(
              height: 5,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SranKText(
                  TxtName: 'Full Address*',
                  Txtsize: textSize,
                ),
                SranKText(
                  TxtName: 'You can change your address.',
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
                Container(
                  width: MediaQuery.of(context).size.width / 1.8,
                  child: Column(
                    children: [
                      FromTextField(
                        controller: provider.pincodeController,
                        hintText: "Pincode",
                        prefixIcon: FontAwesomeIcons.mapPin,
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
                Container(
                  width: MediaQuery.of(context).size.width / 2 - 65,
                  height: 45,
                  child: useMyLocationButton(onPressed: () {
                    Consumer<AddressProvider>(
                      builder: (context, home, child) {
                        return SranKText(
                          TxtName: home.placemark != null
                              ? "${home.placemark!.subLocality}, ${home.placemark!.locality}"
                              : "please wait...",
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
                Container(
                  width: MediaQuery.of(context).size.width / 2 - 25,
                  child: Column(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FromTextField(
                            controller: provider.stateController,
                            hintText: "State (required)",
                            errorText: provider.fieldErrors['state'],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 8,
                ),
                Container(
                  width: MediaQuery.of(context).size.width / 2 - 25,
                  child: Column(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FromTextField(
                            controller: provider.cityController,
                            hintText: "City (required)",
                            errorText: provider.fieldErrors['city'],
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
              hintText: "House No., Building Name (required)",
              errorText: provider.fieldErrors['house'],
            ),
            FromTextField(
              controller: provider.roadNameController,
              hintText: "Road Name, Area, Clony (required)",
              errorText: provider.fieldErrors['road'],
            ),
            SranKText(
              TxtName: 'Established*',
              Txtsize: textSize,
            ),
            FromTextField(
              enabled: false,
              controller: provider.estdController,
              hintText: "Established",
              prefixIcon: FontAwesomeIcons.hourglassStart,
              keyboardType: TextInputType.number,
              inputFormatters: [
                LengthLimitingTextInputFormatter(4),
                FilteringTextInputFormatter.digitsOnly,
              ],
            ).onTap(() {
              showYearPickerDialog(
                context: context,
                controller: provider.estdController,
                endYear: 2025, // only up to year 2025
              );
            }),
            SranKText(
              TxtName: 'Tag Line*',
              Txtsize: textSize,
            ),
            FromTextField(
              controller: provider.tagLineController,
              hintText: "Tag Line",
              prefixIcon: FontAwesomeIcons.bullhorn,
              maxLines: 2,
            ),
            SranKText(
              TxtName: 'Descriptions*',
              Txtsize: textSize,
            ),
            FromTextField(
              controller: provider.descController,
              hintText: "Descriptions",
              prefixIcon: FontAwesomeIcons.fileAlt,
              errorText: provider.fieldErrors['description'],
              maxLines: provider.decSize,
            ),
            SranKText(
              TxtName: 'Payment Mode Accepted By Your Business*',
              Txtsize: textSize,
              textlength: 100,
            ),
            SizedBox(
              height: 10,
            ),
            paymentModeGroupedSelector(context),

            const Text(
              'Upload Business Logo (Optional)',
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
            const Text(
              'Upload Business Brochure (Optional)',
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
                      child: const Center(
                        child: Text(
                          'Select Brochure',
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
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SrankButton(
                  text: '     Next     ',
                  onPressed: () async {
                    final provider = context.read<UpdateFlowProvider>();
                    final categoryProvider = context.read<CategoryProvider>();
                    final isSelectSubCategory = context
                        .read<SelectedSubCategoryProvider>()
                        .selectedSubCategories;
                    var isSelectedCategory = categoryProvider.selectedCategories;
                    final subCategoryProvider = context.read<SubCategory>();
                    bool isValid = provider.validateBusinessForm(!(business != null),categoryProvider,
                        subCategoryProvider, isSelectSubCategory, true);
                    final pay =
                        Provider.of<PaymentModeProvider>(context, listen: false)
                            .selectedModes; // Pass the CategoryProvider here
                    Map<String, String> businessData = {
                      "businessName": provider.businessNameController.text,
                      "isSelectCategoryId":
                          isSelectedCategory.map((e) => e.id.toString()).join(','),
                      "isSelectCategoryName":
                          isSelectedCategory.map((e) => e.categoryName).join(','),
                      "isSelectSubCategoryId":
                          isSelectSubCategory.map((e) => e.id).join(','),
                      "isSelectSubCategoryName": isSelectSubCategory.map((e) => e.categoryName).join(','),
                      "businessType": Provider.of<AddBusinessCategory>(context, listen: false).businessType,
                      "personName": provider.personNameController.text,
                      "phone": provider.businessPhoneController.text,
                      "whatApps": provider.businesswhatAppController.text,
                      "email": provider.businessEmailController.text,
                      "address": provider.houseNoController.text,
                      "area": provider.roadNameController.text,
                      "city": provider.cityController.text,
                      "state": provider.stateController.text,
                      "pinCode": provider.pincodeController.text,
                      "tagLine": provider.tagLineController.text,
                      "description": provider.descController.text,
                      "establish": provider.estdController.text,
                      "payments": formatModes(pay)
                    };
                    final userProvider =
                        Provider.of<UserProvider>(context, listen: false);
                    final categoryProvid =
                        Provider.of<AddBusinessCategory>(context, listen: false);
                    bool isVali = categoryProvid.validateBusinessType();
                    if (isValid &&
                        pay.isNotEmpty &&
                        provider.emailVerified && isVali) {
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

                      final success =
                          response != null && response.statusCode == 200;
                      if (success) {
                        if (provider.businessId == null ||
                            provider.businessId == '') {
                          await provider.setBusinessId(businessId);
                        }
                        provider.nextStep();
                        userProvider.fetchBusinessList();
                        progress.hide();
                        showCustomSnackBar("Wow ", 'Details saved successfully!');
                      }
                    } else {
                      progress.hide();
                      showCustomSnackBar('Ohh No!', 'Please FillUp Required Fields',
                          color: Colors.red.shade700);
                    }
                  },
                ),
              ],
            ),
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

    String _formatTime(TimeOfDay? time) {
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
                label: const Text("Custom Time"),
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
                label: const Text("24 Hours"),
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
                                "Open: ${_formatTime(openingTime)}",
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
                                "Close: ${_formatTime(closingTime)}",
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
        }).toList(),

        const SizedBox(height: 10),
        // Navigation buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: 150,
              child: SrankButton(
                text: 'Back',
                onPressed: provider.previousStep,
                backColor: Colors.grey,
              ),
            ),
            SizedBox(
              width: 150,
              child: SrankButton(
                text: 'Next',
                onPressed: () => _submitBusinessHours(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  void _submitBusinessHours(BuildContext context) async {
    final provider = context.read<UpdateFlowProvider>();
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
    String _to24h(TimeOfDay t) =>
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
        openStrs.add(ot != null ? _to24h(ot) : '');
        closeStrs.add(ct != null ? _to24h(ct) : '');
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
      provider.nextStep();
      showCustomSnackBar('Wow!', 'Hours saved successfully!');
    }
  }

  Widget _BusinessProfileUpload(
      BuildContext context, UpdateFlowProvider provider) {

    final existingImages = businessImg ?? []; // Handle null safely
    final totalImages = existingImages.length + provider.selectedImages.length;
    final canAddMore = totalImages < 5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Upload Business Photos*',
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
                     setState(() {
                     });
                    },
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, color: Colors.white, size: 20),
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
                        child: const Icon(Icons.close, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),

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

        // Navigation Buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: 150,
              child: SrankButton(
                text: 'Back',
                onPressed: provider.previousStep,
                backColor: Colors.grey,
              ),
            ),
            SizedBox(
              width: 150,
              child: SrankButton(
                text: 'Next',
                onPressed: () async {


                  try {
                    if (provider.selectedImages.isEmpty) {
                      provider.nextStep();
                      return;
                    }
                    progress.show();
                    final res = await SrankBazaar.addBusinessImageUpload(provider);

                    if (res != null && res.statusCode == 200) {
                      provider.nextStep();
                    }
                  } finally {
                    progress.hide(); // 🔥 ONLY HERE
                  }

                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),
      ],
    );
  }


  Widget _BusinessServices(BuildContext context, UpdateFlowProvider provider) {
    final textSize = 14.0;

    return Stack(
      children: [
        /// MAIN SCROLL CONTENT
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// =======================
              /// SERVICES SECTION
              /// =======================
              buildServiceHeader(
                buttonText: provider.selectedServices.isEmpty
                    ? 'Add Service'
                    : 'Add More Services',
                onTap: () => _openServiceSheet(context, provider),
              ),

              const SizedBox(height: 12),

              if (provider.selectedServices.isNotEmpty)
                _buildServiceList(provider),

              const SizedBox(height: 30),
              const Divider(thickness: 1),
              const SizedBox(height: 25),

              /// =======================
              /// PRODUCTS SECTION
              /// =======================
              buildServiceHeader(
                buttonText: provider.products.isEmpty
                    ? 'Add Product'
                    : 'Add More Products',
                onTap: () => _openProductSheet(context, provider),
              ),

              const SizedBox(height: 12),

              if (provider.products.isNotEmpty)
                _buildProductList(provider),

              const SizedBox(height: 40),
            ],
          ),
        ),

        /// =======================
        /// FIXED BOTTOM BAR
        /// =======================
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: SrankButton(
                      text: 'Back',
                      onPressed: provider.previousStep,
                      backColor: Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SrankButton(
                      text: 'Next',
                      onPressed: () async {
                        if (provider.selectedServices.isEmpty) {
                          showCustomSnackBar(
                            "Ohh No!",
                            'Please add at least one service',
                            color: Colors.red,
                          );
                          return;
                        }

                        progress.show();
                        final response =
                        await SrankBazaar.addBusinessServices(provider);
                        progress.hide();

                        if (response?.statusCode == 200) {
                          provider.nextStep();
                          showCustomSnackBar("Wow!", "Services Added");
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }


  void _openServiceSheet(
      BuildContext context, UpdateFlowProvider provider) {

    onSheetShowContents(
      context,
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// Header
            const Text(
              'Add Service',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            /// Service Name
            SranKText(TxtName: 'Service Name*', Txtsize: 14),
            FromTextField(
              controller: provider.businessServicesController,
              hintText: "Service Name",
              prefixIcon: FontAwesomeIcons.briefcase,
            ),

            const SizedBox(height: 14),

            /// Service Fee
            SranKText(TxtName: 'Service Fee (Optional)', Txtsize: 14),
            FromTextField(
              controller: provider.businessFeeController,
              hintText: "Service Fee",
              prefixIcon: FontAwesomeIcons.tag,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 24),

            /// Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SrankButton(
                    text: 'Save',
                    onPressed: () {
                      final name = provider
                          .businessServicesController.text
                          .trim();
                      final fee = provider
                          .businessFeeController.text
                          .trim();

                      if (name.isEmpty) {
                        showCustomSnackBar(
                          'Ohh No!',
                          'Service name is required',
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

  void _openProductSheet(
      BuildContext context, UpdateFlowProvider provider) {

    onSheetShowContents(
      context,
      Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text(
                'Add Product',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              SranKText(TxtName: 'Product Name*', Txtsize: 14),
              FromTextField(
                controller: provider.businessProductNameController,
                hintText: "Product Name",
                prefixIcon: FontAwesomeIcons.briefcase,
              ),

              const SizedBox(height: 14),

              SranKText(TxtName: 'Description', Txtsize: 14),
              FromTextField(
                controller: provider.businessProductDescController,
                hintText: "Description",
                prefixIcon: FontAwesomeIcons.alignLeft,
              ),

              const SizedBox(height: 14),

              SranKText(TxtName: 'Price', Txtsize: 14),
              FromTextField(
                controller: provider.businessProductFeeController,
                hintText: "Price",
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 14),

              SranKText(TxtName: 'Discount %', Txtsize: 14),
              FromTextField(
                controller: provider.businessProductDiscountController,
                keyboardType: TextInputType.number, hintText: 'Discount ',
              ),

              const SizedBox(height: 14),

              SranKText(TxtName: 'Product Image*', Txtsize: 14),
              const SizedBox(height: 8),

              GestureDetector(
                onTap: () async => await _pickProductImage(context, provider),
                child: provider.productImage == null
                    ? Container(
                  height: 90,
                  width: 90,
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green),
                  ),
                  child: const Icon(Icons.add_a_photo,
                      color: Colors.green),
                )
                    : ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(provider.productImage!.path),
                    height: 90,
                    width: 90,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SrankButton(
                      text: 'Save Product',
                      onPressed: () {
                        if (provider.businessProductNameController.text
                            .trim()
                            .isEmpty ||
                            provider.productImage == null) {
                          showCustomSnackBar(
                            'Ohh No!',
                            'Product name & image required',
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
                          productImagePath:
                          provider.productImage!.path,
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
                : const Text('No Fee'),
            trailing: IconButton(
              icon: const Icon(Icons.close, color: Colors.red),
              onPressed: () =>
                  provider.removeService(service['name'] ?? ''),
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
              onPressed: () => provider.products.removeAt(index),
            ),
          ),
        );
      },
    );
  }


  Widget _BusinessProduct(BuildContext context, UpdateFlowProvider provider) {
    double textSize = 14;

    void _clearProductForm() {
      provider.businessProductNameController.clear();
      provider.businessProductDescController.clear();
      provider.businessProductFeeController.clear();
      provider.businessProductDiscountController.clear();
      provider.removesetProductImage();
    }

    void _showError(String message) {
      showCustomSnackBar('Oh no!', message, color: Colors.red.shade700);
    }

    bool _validateProductFields() {
      return provider.businessProductNameController.text.trim().isNotEmpty &&
          provider.productImage != null;
    }

    void _addProductAndClearForm() {
      provider.addProduct(
        productName: provider.businessProductNameController.text.trim(),
        productDescription: provider.businessProductDescController.text.trim(),
        productPrice: provider.businessProductFeeController.text.trim(),
        productDiscount: provider.businessProductDiscountController.text.trim(),
        productImagePath: provider.productImage!.path,
      );
      _clearProductForm();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SranKText(TxtName: 'Product Name', Txtsize: textSize),
        FromTextField(
          controller: provider.businessProductNameController,
          hintText: "Product Name",
          prefixIcon: FontAwesomeIcons.briefcase,
        ),
        const SizedBox(height: 15),
        SranKText(TxtName: 'Enter Product Description', Txtsize: textSize),
        FromTextField(
          controller: provider.businessProductDescController,
          hintText: "Enter Product Description",
          prefixIcon: FontAwesomeIcons.tag,
        ),
        const SizedBox(height: 15),
        SranKText(TxtName: 'Product Price', Txtsize: textSize),
        FromTextField(
          controller: provider.businessProductFeeController,
          hintText: "Product Price",
          prefixIcon: FontAwesomeIcons.briefcase,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 15),
        SranKText(TxtName: 'Enter Product Discount', Txtsize: textSize),
        FromTextField(
          controller: provider.businessProductDiscountController,
          hintText: "Enter Product Discount",
          prefixIcon: FontAwesomeIcons.tag,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 10),
        SranKText(TxtName: 'Product Image', Txtsize: textSize),
        const SizedBox(height: 9),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () async => await _pickProductImage(context, provider),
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
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 180,
              child: SrankButton(
                text: 'Add Products',
                onPressed: () {
                  if (_validateProductFields()) {
                    _addProductAndClearForm();
                  } else {
                    _showError(
                        'Please enter a product name and select an image');
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (provider.products.isNotEmpty) ...[
          const Text(
            'Added Products',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: provider.products.length,
            itemBuilder: (context, index) {
              final product = provider.products[index];
              return Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                elevation: 2,
                child: ListTile(
                  leading: product['image'] != null
                      ? Image.file(
                    File(product['image']),
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                  )
                      : const Icon(FontAwesomeIcons.briefcase,
                      color: Colors.green),
                  title: Text(
                    product['name'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${product['description']} \nPrice: ₹${product['price']} \nDiscount: ${product['discount']}%',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: () {
                      provider.products.removeAt(index);
                    },
                  ),
                ),
              );
            },
          ),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: 150,
              child: SrankButton(
                text: 'Back',
                onPressed: provider.previousStep,
                backColor: Colors.grey,
              ),
            ),
            SizedBox(
              width: 150,
              child: SrankButton(
                text: 'Submit',
                onPressed: () async {
                  if (_validateProductFields()) {
                    _addProductAndClearForm();
                  }

                  if (provider.products.isNotEmpty) {
                    progress.show();
                    provider.nextStep();
                    final response = await SrankBazaar.addBusinessProduct(provider);
                    progress.hide();

                    if (response != null && response.statusCode == 200) {
                      showCustomSnackBar("Wow!", 'Product Saved Successfully!');
                      provider.removeBusinessId();
                      Navigator.of(context).pop();
                    } else {
                      _showError("Something went wrong. Try again!");
                    }
                  } else {
                    _showError(
                        'Please add at least one product before submitting.');
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }


  Widget _buildSummaryStep(UpdateFlowProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Name: ${provider.name}"),
        Text("Address: ${provider.address}"),
        Text("Picture: ${provider.pictureUrl}"),
        // Add any other fields like services/products
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ElevatedButton(
                onPressed: provider.previousStep, child: const Text("Back")),
            ElevatedButton(
              onPressed: () {},
              child: const Text("Submit"),
            ),
          ],
        ),
      ],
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
                        ? "Unselect All"
                        : "Select All",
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
                  : null,
              onTap: () => provider.toggleMode(mode),
            );
          }).toList(),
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
                'Please select at least one payment mode',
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
        "Use Location",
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
              toolbarTitle: 'Crop Image',
              toolbarColor: Colors.green,
              toolbarWidgetColor: Colors.white,
              activeControlsWidgetColor: Colors.green,
              initAspectRatio: CropAspectRatioPreset.original,
              lockAspectRatio: false,
            ),
            IOSUiSettings(
              title: 'Crop Image',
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
        const SnackBar(content: Text('Failed to pick or crop image.')),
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
              toolbarTitle: 'Crop Logo',
              toolbarColor: Colors.green,
              toolbarWidgetColor: Colors.white,
              activeControlsWidgetColor: Colors.green,
              initAspectRatio: CropAspectRatioPreset.original,
              lockAspectRatio: false,
            ),
            IOSUiSettings(
              title: 'Crop Logo',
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
        const SnackBar(content: Text('Failed to pick or crop logo.')),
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
              toolbarTitle: 'Crop Logo',
              toolbarColor: Colors.green,
              toolbarWidgetColor: Colors.white,
              activeControlsWidgetColor: Colors.green,
              initAspectRatio: CropAspectRatioPreset.original,
              lockAspectRatio: false,
            ),
            IOSUiSettings(
              title: 'Crop Logo',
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
        const SnackBar(content: Text('Failed to pick or crop image.')),
      );
    }
  }
}
