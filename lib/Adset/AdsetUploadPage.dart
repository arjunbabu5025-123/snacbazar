import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/Constant/ConstantColor.dart';
import 'package:srankbazaar/CustomWidget/SrankText.dart';
import 'package:srankbazaar/SrankBazaar.dart';
import 'package:srankbazaar/bittudev.dart';
import '../CustomFunction.dart';
import '../CustomWidget/CustomDivider.dart';
import '../CustomWidget/TextFieldaddBusiness.dart';
import '../Model/Dynamic/Category.dart';
import 'AdsetProvider/AdsetProvider.dart';
import 'AdsetProvider/AdsetProviderHome.dart';
import 'Model/AdSetUpload.dart';

class AdsetUploadPage extends StatelessWidget {
  const AdsetUploadPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AdsetProvider>(context);
    final categoryProvider = Provider.of<UserProvider>(context);
    final subCategoryProvider = Provider.of<SubCategory>(context);

    List<Category> filteredSubcategories = provider.selectedCategory != null
        ? subCategoryProvider
            .subCategoryFilterFun(provider.selectedCategory!.id)
        : [];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: CustomColor.topBars,
        title: const Text("Upload Adset"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader('Customer Details (For Billing)'),
            const SizedBox(height: 10),
            _buildLabeledField(
                'Full Name',
                provider.nameController,
                Icons.person_outline,
                provider.fieldErrors['name'],
                () => provider.clearError('name')),
            _buildLabeledField(
                'Mobile Number',
                provider.numberController,
                Icons.phone_android,
                provider.fieldErrors['number'],
                () => provider.clearError('number'),
                keyboardType: TextInputType.phone),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildLabeledField(
                          'Business Email',
                          provider.emailController,
                          Icons.email_outlined,
                          provider.fieldErrors['email'],
                          () => provider.clearError('email'),
                          keyboardType: TextInputType.emailAddress,
                          enabled: provider.emailTextVisible),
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

                // Show verification input if requested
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
            _buildLabeledField(
                'Address',
                provider.addressController,
                Icons.location_on_outlined,
                provider.fieldErrors['address'],
                () => provider.clearError('address')),
            _buildLabeledFieldPin(
                'PinCode',
                provider,
                Icons.pin_drop_outlined,
                provider.fieldErrors['pincode'],
                () => provider.clearError('pincode'),
                keyboardType: TextInputType.number),
            _buildLabeledField(
                'Business/Company Name',
                provider.businessNameController,
                Icons.business_outlined,
                provider.fieldErrors['businessName'],
                () => provider.clearError('businessName')),
            const SranKText(
                TxtName: 'Do You have GST Number? (Optional)',
                Txtsize: 15,
                textlength: 100),
            FromTextField(
              controller: provider.gstNumberController,
              hintText: "GST Number (Optional)",
              prefixIcon: Icons.description_outlined,
              errorText: provider.fieldErrors['gst'],
              onChanged: (_) => provider.clearError('gst'),
            ),
            _buildHeader('Upload Adset Image'),
            GestureDetector(
              onTap: () {
                if (provider.selectedImage == null) {
                  provider.pickImage();
                } else {
                  // Show remove or replace option
                  showModalBottomSheet(
                    context: context,
                    builder: (context) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.image),
                          title: const Text("Change Image"),
                          onTap: () {
                            Navigator.pop(context);
                            provider.pickImage();
                          },
                        ),
                        CustomDivider(),
                        ListTile(
                          leading: const Icon(Icons.delete),
                          title: const Text("Remove Image"),
                          onTap: () {
                            Navigator.pop(context);
                            provider.clearImage();
                          },
                        ),
                        CustomDivider(),
                        SizedBox(
                          height: 30,
                        )
                      ],
                    ),
                  );
                }
              },
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white,
                ),
                child: provider.selectedImage == null
                    ? const Center(
                        child: Text("Tap to upload image"),
                      )
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              provider.selectedImage!,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black45,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            if (provider.fieldErrors['image'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(
                  provider.fieldErrors['image']!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            const SizedBox(height: 10),
            _buildHeader('Select Adset type'),
            const SizedBox(height: 10),
            Row(
              children: ['Dashboard', 'Category']
                  .map((item) => _buildToggleButton(context, item, provider))
                  .toList(),
            ),
            const SizedBox(height: 10),
            if (provider.selectedSection == "Dashboard")
              _buildDashboardSection(context, provider),
            if (provider.selectedSection == "Category")
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCategorySection(context, provider, categoryProvider,
                      filteredSubcategories),
                  if (provider.fieldErrors['category'] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, left: 4),
                      child: Text(
                        provider.fieldErrors['category']!,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(child: _buildBottomBar(context, provider)),
    );
  }

  Widget _buildHeader(String text) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [SranKText(TxtName: text, Txtsize: 19, textlength: 100)]);

  Widget _buildLabeledField(
    String label,
    TextEditingController controller,
    IconData icon,
    String? error,
    VoidCallback clearError, {
    TextInputType keyboardType = TextInputType.text,
    bool enabled = true, // 👈 optional with default true
  }) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SranKText(TxtName: label, Txtsize: 14),
          FromTextField(
            enabled: enabled,
            controller: controller,
            hintText: label,
            prefixIcon: icon,
            errorText: error,
            keyboardType: keyboardType,
            onChanged: (_) => clearError(),
          ),
        ],
      );

  Widget _buildLabeledFieldPin(String label, AdsetProvider provider,
          IconData icon, String? error, VoidCallback clearError,
          {TextInputType keyboardType = TextInputType.text}) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SranKText(TxtName: label, Txtsize: 14),
        FromTextField(
          controller: provider.pincodeController,
          hintText: label,
          prefixIcon: icon,
          errorText: error,
          keyboardType: keyboardType,
          onChanged: (st) async {
            clearError();
            if (st.length == 6) {
              final result = await SrankBazaar.getDistrictState(pinCode: st);
              if (result != null) {
                provider.stateController.text = result['state'].toString();
                provider.districtController.text =
                    result['district'].toString();
              } else {}
            } else {
              provider.stateController.clear();
              provider.districtController.clear();
            }
          },
          inputFormatters: [
            LengthLimitingTextInputFormatter(6),
            FilteringTextInputFormatter.allow(RegExp(r'.*')),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: FromTextField(
                controller: provider.stateController,
                hintText: "State (required)",
                errorText: provider.fieldErrors['state'],
                enabled: false,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FromTextField(
                controller: provider.districtController,
                hintText: "City (required)",
                errorText: provider.fieldErrors['city'],
                enabled: false,
              ),
            ),
          ],
        ),
      ]);

  Widget _buildToggleButton(
      BuildContext context, String item, AdsetProvider provider) {
    final isSelected = provider.selectedSection == item;
    return Expanded(
      child: GestureDetector(
        onTap: () => provider.setSelectedSection(item),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? Colors.green : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade400),
          ),
          child: Center(
            child: Text(
              item,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardSection(BuildContext context, AdsetProvider provider) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SranKText(TxtName: 'Selected Banner', Txtsize: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDropdown<String>(
                provider.businessTypeList,
                provider.businessType,
                'Select Banner Position',
                (val) => provider.setBusinessType(context, val)),
            if (provider.fieldErrors['banner'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(
                  provider.fieldErrors['banner']!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
          ],
        ),
        if (provider.businessType != null)
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 15),
            SranKText(TxtName: 'Selected Banner', Txtsize: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDropdown<String>(
                    provider.adsetSelectList,
                    provider.adsetSelectPlan,
                    'Select Plans',
                    (val) => provider.setSelectPlan(context, val)),
                if (provider.fieldErrors['plans'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 4),
                    child: Text(
                      provider.fieldErrors['plans']!,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ]),
      ]);

  Widget _buildCategorySection(
          BuildContext context,
          AdsetProvider provider,
          UserProvider categoryProvider,
          List<Category> filteredSubcategories) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SranKText(TxtName: 'Selected Category', Txtsize: 14),
            _buildDropdown<Category>(
                categoryProvider.category,
                provider.selectedCategory,
                'Select Category',
                (cat) => provider.setSelectedCategory(cat)),
          ],
        ),
        const SizedBox(height: 10),
        if (provider.selectedCategory != null &&
            filteredSubcategories.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SranKText(TxtName: 'Selected SubCategory', Txtsize: 14),
              _buildDropdown<Category>(
                  filteredSubcategories,
                  provider.selectedSubCategory,
                  'Select Subcategory',
                  (sub) => provider.setSelectedSubCategory(sub)),
            ],
          ),
        if (provider.selectedCategory != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SranKText(TxtName: 'Selected Plans', Txtsize: 14),
              _buildDropdown<String>(
                  provider.adsetSelectList,
                  provider.adsetSelectPlan,
                  'Select Plans',
                  (val) => provider.setSelectPlan(context, val)),
              if (provider.fieldErrors['plans'] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Text(
                    provider.fieldErrors['plans']!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
            ],
          ),
      ]);

  Widget _buildDropdown<T>(
          List items, T? value, String hint, Function(T?) onChanged) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(12)),
        height: 50,
        width: double.infinity,
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            isExpanded: true,
            value: value,
            hint: Text(hint,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey)),
            items: items.map((item) {
              if (item is Map<String, String>) {
                return DropdownMenuItem<T>(
                    value: item['value'] as T, child: Text(item['title']!));
              } else if (item is Category) {
                return DropdownMenuItem<T>(
                    value: item as T,
                    child: Text(capitalizeFirstLetter(str: item.categoryName)));
              }
              return DropdownMenuItem<T>(
                value: null,
                child: const Text("Invalid"),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      );

  Widget _buildBottomBar(BuildContext context, AdsetProvider adSetProvide) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
                // ignore: deprecated_member_use
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, -2))
          ],
          borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20), topRight: Radius.circular(20)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Total Amount',
                    style: TextStyle(fontSize: 13, color: Colors.grey)),
                Text(
                  '₹ ${adSetProvide.priceAdSet ?? 0}',
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black),
                ),
              ],
            ),
            ElevatedButton(
              onPressed: () async {
                if (adSetProvide.validateFields() &&
                    adSetProvide.priceAdSet != null) {
                  // ✅ Capture read() BEFORE await
                  final adsetProviderHome = context.read<Adsetproviderhome>();

                  final adSetUpload = AdsetUploadModel(
                    userId: UserRepository.getSUID()!,
                    fullname: adSetProvide.nameController.text,
                    mobile: adSetProvide.numberController.text,
                    email: adSetProvide.emailController.text,
                    address: adSetProvide.addressController.text,
                    pincode: adSetProvide.pincodeController.text,
                    gstNumber: adSetProvide.gstNumberController.text,
                    companyName: adSetProvide.businessNameController.text,
                    bcategory: adSetProvide.selectedCategory?.id ??
                        getBannerCode(adSetProvide.businessType ?? ''),
                    state: adSetProvide.stateController.text,
                    district: adSetProvide.districtController.text,
                    adsettype: "For ${adSetProvide.selectedSection}",
                    months: adSetProvide.adsetSelectPlan!,
                    bannerPlace: adSetProvide.selectedSection == "Dashboard"
                        ? adSetProvide.businessType!
                        : "Category",
                    price: adSetProvide.priceAdSet!,
                    imagePath: adSetProvide.selectedImage!.path,
                  );

                  final response =
                      await SrankBazaar.uploadAdsetWithImage(adSetUpload);

                  if (response != null && response.statusCode == 200) {
                    if (!context.mounted) return; // ✅ PREVENT CRASH

                    adSetProvide.clearAllFields();

                    Get.snackbar(
                      'Banner Ad Request',
                      'Your banner ad request has been submitted successfully.\n\nOur team will review it shortly.',
                    );

                    // ❌ NO MORE context.read AFTER await
                    adsetProviderHome.adsetHistory();

                    Get.offNamed('/adsetHistory');
                  } else {
                    if (!context.mounted) return;
                    Get.snackbar('Error',
                        '❌ Submission failed: ${response?.statusCode}');
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Save Now',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ),
          ],
        ),
      );

  String getBannerCode(String banner) {
    switch (banner.trim().toLowerCase()) {
      case 'top banner':
        return "1";
      case 'middle banner':
        return "2";
      case 'bottom banner':
        return "3";
      default:
        return "0"; // invalid or unknown banner
    }
  }
}
