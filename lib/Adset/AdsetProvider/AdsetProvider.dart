import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../CustomFunction.dart';
import '../../Model/Dynamic/Category.dart';
import '../../SrankBazaar.dart';
import '../../UserRepository.dart';
import '../../service/media_recovery_service.dart';
import 'AdsetProviderHome.dart';
import 'package:get/get.dart';

class AdsetProvider with ChangeNotifier {
  // Text Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController numberController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController districtController = TextEditingController();
  final TextEditingController businessNameController = TextEditingController();
  final TextEditingController gstNumberController = TextEditingController();

  final TextEditingController emailOtpController = TextEditingController();

  bool _emailVerificationVisible = false;
  bool _emailTextFieldVisible = true;
  bool _emailVerified = false;

  bool get emailVerificationVisible => _emailVerificationVisible;
  bool get emailVerified => _emailVerified;
  bool get emailTextVisible => _emailTextFieldVisible;
  String? _generatedOtp;

  void showEmailVerificationField() {
    final email = emailController.text.trim();
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

    if (email.isEmpty || !emailRegex.hasMatch(email)) {
      fieldErrors['email'] = 'enter_valid_email'.tr;
    } else {
      fieldErrors.remove('email');
      _emailVerificationVisible = true;
      _emailTextFieldVisible = false;
      _generatedOtp = generate4DigitOtp();
      SrankBazaar.verifyEmailOtp(
        email: email,
        otp: _generatedOtp!, // use stored OTP
        message: 'add_business_verification '.tr,
      ).then((value) {
        notifyListeners();
      });
    }
    notifyListeners();
  }

  // ignore: non_constant_identifier_names
  void ClearVerification() {
    _emailVerificationVisible = false;
    _emailTextFieldVisible = true;
    _emailVerified = false;
    emailOtpController.clear();
    notifyListeners();
  }

  void verifyEmailOtp(String otp) {
    otp = otp.trim();

    if (otp.isEmpty) {
      fieldErrors['otp'] = 'enter_otp'.tr;
    } else {
      fieldErrors.remove('otp');

      if (otp == _generatedOtp) {
        _emailVerified = true;
        _emailVerificationVisible = false;
      } else {
        fieldErrors['otp'] = 'enter_valid_otp'.tr;
      }
    }
    notifyListeners();
  }

  // Validation Errors
  Map<String, String?> fieldErrors = {};

  // Validation Function
  bool validateFields() {
    fieldErrors.clear();
    bool isValid = true;

    final emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");
    final numberRegex = RegExp(r'^[0-9]{10}$');
    final pincodeRegex = RegExp(r'^[0-9]{6}$');

    if (nameController.text.trim().isEmpty) {
      fieldErrors['name'] = "enter_full_name".tr;
      isValid = false;
    }

    if (!numberRegex.hasMatch(numberController.text.trim())) {
      fieldErrors['number'] = "enter_valid_mobile".tr;
      isValid = false;
    }

    if (!emailRegex.hasMatch(emailController.text.trim())) {
      fieldErrors['email'] = "enter_valid_email".tr;
      isValid = false;
    } else if (!_emailVerified) {
      fieldErrors['email'] = 'email_not_verified'.tr;
      verifyEmailOtp(emailOtpController.text.trim());
      isValid = false;
    }

    if (addressController.text.trim().isEmpty) {
      fieldErrors['address'] = "enter_address".tr;
      isValid = false;
    }

    if (!pincodeRegex.hasMatch(pincodeController.text.trim())) {
      fieldErrors['pincode'] = "enter_valid_pincode".tr;
      isValid = false;
    } else if (stateController.text.isEmpty &&
        districtController.text.isEmpty) {
      fieldErrors['pincode'] = "enter_valid_pincode".tr;
      isValid = false;
    }

    if (businessNameController.text.trim().isEmpty) {
      fieldErrors['businessName'] = "enter_business_name".tr;
      isValid = false;
    }

    if (_selectedImage == null) {
      fieldErrors['image'] = "upload_image".tr;
      isValid = false;
    }
    if (_selectedSection == 'Dashboard') {
      if (_businessType == null) {
        fieldErrors['banner'] = "select_banner_place".tr;
        isValid = false;
      }
    }

    if (_adsetSelectPlan == null) {
      fieldErrors['plans'] = "select_plan".tr;
      isValid = false;
    }

    if (_selectedSection != 'Dashboard') {
      if (_selectedCategory == null) {
        fieldErrors['category'] = "select_category".tr;
        isValid = false;
      }
    }
    notifyListeners();
    return isValid;
  }

  // Clear individual error
  void clearError(String key) {
    if (fieldErrors.containsKey(key)) {
      fieldErrors.remove(key);
      notifyListeners();
    }
  }

  // Clear all form fields
  void clearAllFields() {
    nameController.clear();
    numberController.clear();
    emailController.clear();
    addressController.clear();
    pincodeController.clear();
    businessNameController.clear();
    gstNumberController.clear();
    fieldErrors.clear();
    _businessType = null;
    _adsetSelectPlan = null;
    _selectedCategory = null;
    _priceAdSet = "0";
    clearImage();
    _selectedCategory = null;
    _selectedSubCategory = null;
    ClearVerification();
    UserRepository.clearPendingAdsetDraftJson();
    notifyListeners();
  }

  // Dispose
  @override
  void dispose() {
    nameController.dispose();
    numberController.dispose();
    emailController.dispose();
    addressController.dispose();
    pincodeController.dispose();
    stateController.dispose();
    districtController.dispose();
    businessNameController.dispose();
    gstNumberController.dispose();
    emailOtpController.dispose();

    super.dispose();
  }

  // Section Toggle: Dashboard or Category
  String _selectedSection = 'Dashboard';
  String get selectedSection => _selectedSection;
  void setSelectedSection(String section) {
    _selectedSection = section;
    _businessType = null;
    _adsetSelectPlan = null;
    _selectedCategory = null;
    _priceAdSet = "0";
    notifyListeners();
  }

  // Adset Image Upload
  File? _selectedImage;
  File? get selectedImage => _selectedImage;

  Future<void> pickImage() async {
    await saveDraftSnapshot();
    await MediaRecoveryService.instance
        .markPendingMediaContext(MediaRecoveryContext.adsetUpload);
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (pickedFile != null) {
        _selectedImage = File(pickedFile.path);
        notifyListeners();
        clearError('image');
      }
      await MediaRecoveryService.instance.clearPendingMediaContext();
    } catch (e) {
      debugPrint('Adset pickImage error: $e');
      await MediaRecoveryService.instance.clearPendingMediaContext();
    }
  }

  void setRecoveredImage(File file) {
    _selectedImage = file;
    notifyListeners();
    clearError('image');
  }

  Future<void> saveDraftSnapshot() async {
    try {
      final snapshot = <String, dynamic>{
        'name': nameController.text,
        'number': numberController.text,
        'email': emailController.text,
        'address': addressController.text,
        'pincode': pincodeController.text,
        'state': stateController.text,
        'district': districtController.text,
        'businessName': businessNameController.text,
        'gstNumber': gstNumberController.text,
        'selectedSection': _selectedSection,
        'businessType': _businessType,
        'adsetSelectPlan': _adsetSelectPlan,
        'priceAdSet': _priceAdSet,
        'selectedImagePath': _selectedImage?.path,
      };
      await UserRepository.setPendingAdsetDraftJson(jsonEncode(snapshot));
    } catch (e) {
      debugPrint('Adset saveDraftSnapshot error: $e');
    }
  }

  Future<bool> restoreDraftSnapshot() async {
    try {
      final raw = UserRepository.getPendingAdsetDraftJson();
      if (raw == null || raw.isEmpty) return false;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return false;

      nameController.text = decoded['name']?.toString() ?? '';
      numberController.text = decoded['number']?.toString() ?? '';
      emailController.text = decoded['email']?.toString() ?? '';
      addressController.text = decoded['address']?.toString() ?? '';
      pincodeController.text = decoded['pincode']?.toString() ?? '';
      stateController.text = decoded['state']?.toString() ?? '';
      districtController.text = decoded['district']?.toString() ?? '';
      businessNameController.text = decoded['businessName']?.toString() ?? '';
      gstNumberController.text = decoded['gstNumber']?.toString() ?? '';
      _selectedSection = decoded['selectedSection']?.toString() ?? 'Dashboard';
      _businessType = decoded['businessType']?.toString();
      _adsetSelectPlan = decoded['adsetSelectPlan']?.toString();
      _priceAdSet = decoded['priceAdSet']?.toString();

      final imgPath = decoded['selectedImagePath']?.toString();
      if (imgPath != null && imgPath.isNotEmpty && File(imgPath).existsSync()) {
        _selectedImage = File(imgPath);
      }
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Adset restoreDraftSnapshot error: $e');
      return false;
    }
  }

  void clearImage() {
    _selectedImage = null;
    notifyListeners();
  }

  // Business Type Dropdown
  String? _businessType;
  String? get businessType => _businessType;

  void setBusinessType(BuildContext context, String? newValue) {
    _businessType = newValue;
    setpriceAdSet(context);
    clearError('banner');
    notifyListeners();
  }

  List<Map<String, String>> get businessTypeList => [
    {"title": "top_banner".tr, "value": "Top Banner"},
    {"title": "middle_banner".tr, "value": "Middle Banner"},
    {"title": "bottom_banner".tr, "value": "Bottom Banner"},
  ];

  // Plan Dropdown
  String? _adsetSelectPlan;
  String? get adsetSelectPlan => _adsetSelectPlan;

  void setSelectPlan(BuildContext context, String? newValue) {
    _adsetSelectPlan = newValue;
    setpriceAdSet(context);
    clearError('plans');
    notifyListeners();
  }

  List<Map<String, String>> get adsetSelectList => [
    {"title": "one_month".tr, "value": "1 Month"},
    {"title": "three_months".tr, "value": "3 Months"},
  ];

  // Category Dropdown
  Category? _selectedCategory;
  Category? get selectedCategory => _selectedCategory;

  void setSelectedCategory(Category? category) {
    _selectedCategory = category;
    validateFields();
    clearError('category');
    notifyListeners();
  }

  // Subcategory Dropdown
  Category? _selectedSubCategory;
  Category? get selectedSubCategory => _selectedSubCategory;

  void setSelectedSubCategory(Category? value) {
    _selectedSubCategory = value;
    notifyListeners();
  }

  String? _priceAdSet;
  String? get priceAdSet => _priceAdSet;

  void setpriceAdSet(BuildContext context) {
    if (adsetSelectPlan == null || selectedSection.isEmpty) return;

    final String target =
    selectedSection == "Dashboard" ? (businessType ?? "") : "Category";

    if (target.isEmpty) return;

    _priceAdSet = context.read<Adsetproviderhome>().getPrice(
      adsetSelectPlan!,
      "For $selectedSection",
      target,
    );

    notifyListeners();
  }
}