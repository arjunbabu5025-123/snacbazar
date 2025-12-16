import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../CustomFunction.dart';
import '../../Model/Dynamic/Category.dart';
import '../../SrankBazaar.dart';
import 'AdsetProviderHome.dart';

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
      fieldErrors['email'] = 'Enter a valid email';
    } else {
      fieldErrors.remove('email');
      _emailVerificationVisible = true;
      _emailTextFieldVisible = false;
      _generatedOtp = generate4DigitOtp();
      SrankBazaar.verifyEmailOtp(
        email: email,
        otp: _generatedOtp!, // use stored OTP
        message: 'Add Business Verification ',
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
      fieldErrors['otp'] = 'Enter an OTP';
    } else {
      fieldErrors.remove('otp');

      if (otp == _generatedOtp) {
        _emailVerified = true;
        _emailVerificationVisible = false;
      } else {
        fieldErrors['otp'] = 'Enter Valid Otp';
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
      fieldErrors['name'] = "Enter full name";
      isValid = false;
    }

    if (!numberRegex.hasMatch(numberController.text.trim())) {
      fieldErrors['number'] = "Enter valid 10-digit mobile number";
      isValid = false;
    }

    if (!emailRegex.hasMatch(emailController.text.trim())) {
      fieldErrors['email'] = "Enter valid email";
      isValid = false;
    } else if (!_emailVerified) {
      fieldErrors['email'] = 'Enter Email Not Verified';
      verifyEmailOtp(emailOtpController.text.trim());
      isValid = false;
    }

    if (addressController.text.trim().isEmpty) {
      fieldErrors['address'] = "Enter address";
      isValid = false;
    }

    if (!pincodeRegex.hasMatch(pincodeController.text.trim())) {
      fieldErrors['pincode'] = "Enter valid 6-digit pin code";
      isValid = false;
    } else if (stateController.text.isEmpty &&
        districtController.text.isEmpty) {
      fieldErrors['pincode'] = "Enter valid 6-digit pin code";
      isValid = false;
    }

    if (businessNameController.text.trim().isEmpty) {
      fieldErrors['businessName'] = "Enter business/company name";
      isValid = false;
    }

    if (_selectedImage == null) {
      fieldErrors['image'] = "Please upload an image";
      isValid = false;
    }
    if (_selectedSection == 'Dashboard') {
      if (_businessType == null) {
        fieldErrors['banner'] = "Please Select Where Place Banner";
        isValid = false;
      }
    }

    if (_adsetSelectPlan == null) {
      fieldErrors['plans'] = "Please Select Plan";
      isValid = false;
    }

    if (_selectedSection != 'Dashboard') {
      if (_selectedCategory == null) {
        fieldErrors['category'] = "Please Select Category";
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
    businessNameController.dispose();
    gstNumberController.dispose();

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
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      _selectedImage = File(pickedFile.path);
      notifyListeners();
      clearError('image');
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
        {"title": "Top Banner", "value": "Top Banner"},
        {"title": "Middle Banner", "value": "Middle Banner"},
        {"title": "Bottom Banner", "value": "Bottom Banner"},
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
        {"title": "1 Month", "value": "1 Month"},
        {"title": "3 Months", "value": "3 Months"},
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
