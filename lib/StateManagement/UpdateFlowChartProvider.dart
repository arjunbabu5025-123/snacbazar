import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/UserRepository.dart';

import '../CustomFunction.dart';
import '../Model/Dynamic/Category.dart';
import '../Model/Dynamic/hoursModel.dart';
import '../SrankBazaar.dart';
import 'BusinessSubCategory.dart';
import 'FilterProvider.dart';
import 'SelecetedPayment.dart';
import 'SelectedCategory.dart';
import 'SubCategory.dart';

class UpdateFlowProvider with ChangeNotifier {
  int _descSize = 4;
  int get decSize => _descSize;

  void decSizeFun(int i) {
    _descSize = i;
    notifyListeners();
  }

  void resetControllers() {
    businessNameController.clear();
    businessCategoryController.clear();
    businessEmailController.clear();
    businessPhoneController.clear();
    businesswhatAppController.clear();
    pincodeController.clear();
    stateController.clear();
    cityController.clear();
    houseNoController.clear();
    roadNameController.clear();
    estdController.clear();
    tagLineController.clear();
    descController.clear();
    webNameController.clear();
    personNameController.clear();
    businessServicesController.clear();
    businessFeeController.clear();
    businessProductNameController.clear();
    businessProductDescController.clear();
    businessProductDiscountController.clear();
    businessProductFeeController.clear();
    logoImage = null;
    brochureFile = null;
    productImage = null;
    selectedImages.clear();
    selectedServices.clear();
    products.clear();
    _draftToken = null;
    fieldErrors.clear();
    UserRepository.clearPendingDraftToken();
    UserRepository.clearPendingBusinessDraftJson();
    setPageTitle('addBusiness'.tr);
  }

  // handle Page Tittle

  String? _pageTitle = '';

  String? get pageTitle => _pageTitle;

  void setPageTitle(String title) {
    _pageTitle = title;
    notifyListeners();
  }

  //  Handel Business Id & Draft Token
  String? _businessId;
  String? _draftToken;

  String? get businessId =>
      (_businessId != null && _businessId!.isNotEmpty)
          ? _businessId
          : UserRepository.getBusinessIdAdd();
  String? get draftToken =>
      (_draftToken != null && _draftToken!.isNotEmpty)
          ? _draftToken
          : UserRepository.getPendingDraftToken();

  void setDraftToken(String? token) {
    _draftToken = token;
    if (token != null && token.isNotEmpty) {
      UserRepository.setPendingDraftToken(token);
    } else {
      UserRepository.clearPendingDraftToken();
    }
    notifyListeners();
  }

  void clearDraftToken() {
    _draftToken = null;
    UserRepository.clearPendingDraftToken();
    UserRepository.clearPendingBusinessDraftJson();
    notifyListeners();
  }
  // Future<void> loadBusinessId() async {
  //   _businessId = UserRepository.getBusinessIdAdd();
  //   notifyListeners();
  // }

  Future<void> setBusinessId(String id) async {
    _businessId = id;
    await UserRepository.setBusinessIdAdd(id);
    _businessId = UserRepository.getBusinessIdAdd();
    notifyListeners();
  }

  Future<void> removeBusinessId() async {
    await UserRepository.clearBusinessIdAdd();
    _businessId = UserRepository.getBusinessIdAdd();
    await UserRepository.clearPendingBusinessDraftJson();
    notifyListeners();
  }

  /// Persists the in-progress form and selected files so Android process death
  /// during ImagePicker, ImageCropper, or Google Pay does not lose user input.
  Future<void> saveDraftSnapshot(BuildContext context) async {
    try {
      final categoryProvider =
          Provider.of<CategoryProvider>(context, listen: false);
      final subCategoryProvider =
          Provider.of<SelectedSubCategoryProvider>(context, listen: false);
      final businessTypeProvider =
          Provider.of<AddBusinessCategory>(context, listen: false);
      final paymentModeProvider =
          Provider.of<PaymentModeProvider>(context, listen: false);

      final snapshot = <String, dynamic>{
        'step': _step,
        'pageTitle': _pageTitle,
        'businessId': businessId,
        'draftToken': draftToken,
        'businessName': businessNameController.text,
        'businessCategory': businessCategoryController.text,
        'personName': personNameController.text,
        'businessEmail': businessEmailController.text,
        'businessPhone': businessPhoneController.text,
        'businessWhatsapp': businesswhatAppController.text,
        'pincode': pincodeController.text,
        'state': stateController.text,
        'city': cityController.text,
        'houseNo': houseNoController.text,
        'roadName': roadNameController.text,
        'estd': estdController.text,
        'tagLine': tagLineController.text,
        'desc': descController.text,
        'webName': webNameController.text,
        'emailVerified': _emailVerified,
        'emailVerifiedLater': _emailVerifiedLator,
        'sameAsMobile': _sameAsMobile,
        'businessType': businessTypeProvider.businessType,
        'isLockedService': businessTypeProvider.isLockedToServiceProvider,
        'paymentModes': paymentModeProvider.selectedModesString,
        'categories': categoryProvider.selectedCategories
            .map((e) => {'id': e.id, 'name': e.categoryName})
            .toList(),
        'subCategories': subCategoryProvider.selectedSubCategories
            .map((e) => {'id': e.id, 'name': e.categoryName})
            .toList(),
        'logoPath': logoImage?.path,
        'brochurePath': brochureFile?.path,
        'productImagePath': productImage?.path,
        'selectedImagePaths': selectedImages.map((e) => e.path).toList(),
        'selectedServices': selectedServices,
        'products': products,
      };
      await UserRepository.setPendingBusinessDraftJson(jsonEncode(snapshot));
    } catch (e) {
      debugPrint('saveDraftSnapshot error: $e');
    }
  }

  Future<bool> restoreDraftSnapshot(BuildContext context) async {
    try {
      final raw = UserRepository.getPendingBusinessDraftJson();
      if (raw == null || raw.isEmpty) return false;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return false;

      _step = (decoded['step'] is int) ? decoded['step'] as int : 0;
      _pageTitle = decoded['pageTitle']?.toString() ?? 'addBusiness'.tr;

      final savedBusinessId = decoded['businessId']?.toString();
      if (savedBusinessId != null && savedBusinessId.isNotEmpty) {
        _businessId = savedBusinessId;
        await UserRepository.setBusinessIdAdd(savedBusinessId);
      }
      final savedDraftToken = decoded['draftToken']?.toString();
      if (savedDraftToken != null && savedDraftToken.isNotEmpty) {
        _draftToken = savedDraftToken;
        await UserRepository.setPendingDraftToken(savedDraftToken);
      }

      businessNameController.text = decoded['businessName']?.toString() ?? '';
      businessCategoryController.text =
          decoded['businessCategory']?.toString() ?? '';
      personNameController.text = decoded['personName']?.toString() ?? '';
      businessEmailController.text = decoded['businessEmail']?.toString() ?? '';
      businessPhoneController.text = decoded['businessPhone']?.toString() ?? '';
      businesswhatAppController.text =
          decoded['businessWhatsapp']?.toString() ?? '';
      pincodeController.text = decoded['pincode']?.toString() ?? '';
      stateController.text = decoded['state']?.toString() ?? '';
      cityController.text = decoded['city']?.toString() ?? '';
      houseNoController.text = decoded['houseNo']?.toString() ?? '';
      roadNameController.text = decoded['roadName']?.toString() ?? '';
      estdController.text = decoded['estd']?.toString() ?? '';
      tagLineController.text = decoded['tagLine']?.toString() ?? '';
      descController.text = decoded['desc']?.toString() ?? '';
      webNameController.text = decoded['webName']?.toString() ?? '';

      _emailVerified = decoded['emailVerified'] == true;
      _emailVerifiedLator = decoded['emailVerifiedLater'] == true;
      if (_emailVerified) {
        _emailTextFieldVisible = false;
        _emailVerificationVisible = false;
      }
      _sameAsMobile = decoded['sameAsMobile'] == true;

      if (context.mounted) {
        final businessTypeProvider =
            Provider.of<AddBusinessCategory>(context, listen: false);
        if (decoded['isLockedService'] == true) {
          businessTypeProvider.lockToServiceProvider();
        } else {
          businessTypeProvider.unlockBusinessType();
          final bType = decoded['businessType']?.toString();
          if (bType != null && bType.isNotEmpty) {
            businessTypeProvider.setBusinessType(bType);
          }
        }

        final payModes = decoded['paymentModes']?.toString();
        if (payModes != null && payModes.isNotEmpty) {
          Provider.of<PaymentModeProvider>(context, listen: false)
              .setSelectedModesFromString(payModes);
        }

        final rawCats = decoded['categories'];
        if (rawCats is List) {
          final cats = rawCats
              .whereType<Map>()
              .map((m) => CategoryModel(
                    id: m['id']?.toString() ?? '',
                    categoryName: m['name']?.toString() ?? '',
                  ))
              .where((c) => c.id.isNotEmpty)
              .toList();
          Provider.of<CategoryProvider>(context, listen: false)
              .setSelectedCategories(cats);
        }

        final rawSubCats = decoded['subCategories'];
        if (rawSubCats is List) {
          final subProvider = Provider.of<SelectedSubCategoryProvider>(context,
              listen: false);
          subProvider.clearSelectedSubCategories();
          for (final item in rawSubCats.whereType<Map>()) {
            final id = item['id']?.toString() ?? '';
            if (id.isEmpty) continue;
            subProvider.addSubCategory(Category(
              id: id,
              categoryName: item['name']?.toString() ?? '',
              categoryImage: '',
              parentCategory: '',
              haveChild: '',
              searchText: '',
              metaDescription: '',
              title: '',
              alt: '',
            ));
          }
        }
      }

      final logoPath = decoded['logoPath']?.toString();
      if (logoPath != null &&
          logoPath.isNotEmpty &&
          File(logoPath).existsSync()) {
        logoImage = XFile(logoPath);
      }
      final brochurePath = decoded['brochurePath']?.toString();
      if (brochurePath != null &&
          brochurePath.isNotEmpty &&
          File(brochurePath).existsSync()) {
        brochureFile = XFile(brochurePath);
      }
      final productImagePath = decoded['productImagePath']?.toString();
      if (productImagePath != null &&
          productImagePath.isNotEmpty &&
          File(productImagePath).existsSync()) {
        productImage = XFile(productImagePath);
      }
      final rawSelectedImages = decoded['selectedImagePaths'];
      if (rawSelectedImages is List) {
        selectedImages = rawSelectedImages
            .map((e) => e.toString())
            .where((p) => p.isNotEmpty && File(p).existsSync())
            .map((p) => XFile(p))
            .toList();
      }
      final rawServices = decoded['selectedServices'];
      if (rawServices is List) {
        selectedServices = rawServices
            .whereType<Map>()
            .map((m) => m.map((k, v) => MapEntry(k.toString(), v.toString())))
            .toList();
      }
      final rawProducts = decoded['products'];
      if (rawProducts is List) {
        products = rawProducts
            .whereType<Map>()
            .map((m) => m.map((k, v) => MapEntry(k.toString(), v)))
            .toList();
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('restoreDraftSnapshot error: $e');
      return false;
    }
  }

  final businessNameController = TextEditingController();
  final businessCategoryController = TextEditingController();
  final personNameController = TextEditingController();
  final businessEmailController = TextEditingController();
  final businessPhoneController = TextEditingController();
  final businesswhatAppController = TextEditingController();
  final pincodeController = TextEditingController();
  final stateController = TextEditingController();
  final cityController = TextEditingController();
  final houseNoController = TextEditingController();
  final roadNameController = TextEditingController();
  final estdController = TextEditingController();
  final tagLineController = TextEditingController();
  final descController = TextEditingController();
  final webNameController = TextEditingController();
  final businessServicesController = TextEditingController();
  final businessFeeController = TextEditingController();
  final businessProductNameController = TextEditingController();
  final businessProductDescController = TextEditingController();
  final businessProductDiscountController = TextEditingController();
  final businessProductFeeController = TextEditingController();

  final TextEditingController emailOtpController = TextEditingController();

  bool _emailVerificationVisible = false;
  bool _emailTextFieldVisible = true;
  bool _emailVerified = false;

  bool get emailVerificationVisible => _emailVerificationVisible;
  bool get emailVerified => _emailVerified;
  bool get emailTextVisible => _emailTextFieldVisible;
  String? _generatedOtp;

  bool _emailVerifiedLator = false;
  bool get emailVerifiedLator => _emailVerifiedLator;

  void showEmailVerificationField() {
    final email = businessEmailController.text.trim();
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

    if (email.isEmpty || !emailRegex.hasMatch(email)) {
      fieldErrors['email'] = 'error_email_invalid'.tr;
    } else {
      fieldErrors.remove('email');
      _emailVerificationVisible = true;
      _emailTextFieldVisible = false;
      _generatedOtp = generate4DigitOtp();
      SrankBazaar.verifyEmailOtp(
        email: email,
        otp: _generatedOtp!, // use stored OTP
        message: 'add_business_verification'.tr,
      ).then((value) {
        notifyListeners();
      });
    }
    notifyListeners();
  }

  void ClearVerification() {
    _emailVerificationVisible = false;
    _emailTextFieldVisible = true;
    _emailVerified = false;
    _emailVerifiedLator = false;
    emailOtpController.clear();
    fieldErrors.remove('otp');
    fieldErrors.remove('email');
    _sameAsMobile = false;
    notifyListeners();
  }

  void verifyLaterOtp() {
    _emailVerificationVisible = false;
    _emailVerifiedLator = true;
    notifyListeners();
  }

  void verifyedEmail() {
    _emailVerified = true;
    // _emailVerificationVisible = false;
    _emailTextFieldVisible = false;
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

  bool _sameAsMobile = false;

  bool get sameAsMobile => _sameAsMobile;

  void toggleSameAsMobile(bool value) {
    if (!value) {
      businesswhatAppController.clear();
    }
    _sameAsMobile = value;
    notifyListeners();
  }

  Map<String, String?> fieldErrors = {};

  bool validateBusinessForm(
      bool emailOtp,
      CategoryProvider categoryProvider,
      SubCategory subCategoryProvider,
      List<Category> selectedSubCategoryProvider,
      bool checked,
      {bool requireBrochure = false}) {
    bool isValid = true;
    fieldErrors.clear();

    void check(TextEditingController controller, String key, String message) {
      if (controller.text.trim().isEmpty) {
        fieldErrors[key] = message;
        isValid = false;
      } else {
        fieldErrors.remove(key); // ✅ Remove key instead of setting null
      }
    }

    void checkEmail(
        TextEditingController controller, String key, String message) {
      final email = controller.text.trim();
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (email.isEmpty || !emailRegex.hasMatch(email)) {
        fieldErrors[key] = message;
        isValid = false;
      } else {
        fieldErrors.remove(key);
      }
    }

    void checkMobile(
        TextEditingController controller, String key, String message) {
      final text = controller.text.trim();
      if (text.isEmpty || text.length != 10) {
        fieldErrors[key] = message;
        isValid = false;
      } else {
        fieldErrors.remove(key);
      }
    }

    if (checked) {
      // ✅ Validate text fields
      check(
          businessNameController, 'businessName', 'business_name_required'.tr);
      check(
          personNameController, 'personName', 'person_name_required_error'.tr);
      checkEmail(businessEmailController, 'email', 'enter_valid_email'.tr);
      checkMobile(
          businessPhoneController, 'phone', 'enter_valid_10_digit_number'.tr);
      check(businesswhatAppController, 'whatapp', 'error_whatsapp_required'.tr);
      check(pincodeController, 'pincode', 'pincode_required'.tr);
      check(stateController, 'state', 'state_business_required'.tr);
      check(cityController, 'city', 'city_is_required'.tr);
      check(houseNoController, 'house', 'house_required'.tr);
      check(roadNameController, 'road', 'road_required'.tr);
      check(descController, 'description', 'description_required'.tr);
      if (!_emailVerifiedLator && !_emailVerified) {
        if (emailOtp && !_emailTextFieldVisible) {
          check(emailOtpController, 'otp', "invalid_otp".tr);
        }
      }
    }

    if (requireBrochure) {
      if (brochureFile == null) {
        fieldErrors['brochure'] = 'Brochure PDF is required (max 10 MB)';
        isValid = false;
      } else {
        final file = File(brochureFile!.path);
        if (!brochureFile!.path.toLowerCase().endsWith('.pdf') ||
            !file.existsSync()) {
          fieldErrors['brochure'] = 'Please select a valid PDF file';
          isValid = false;
        } else if (file.lengthSync() > 10 * 1024 * 1024) {
          fieldErrors['brochure'] = 'Brochure PDF must be 10 MB or less';
          isValid = false;
        } else {
          fieldErrors.remove('brochure');
        }
      }
    }

    // ✅ Category validation
    if (categoryProvider.selectedCategories.isEmpty) {
      fieldErrors['category'] = 'select_at_least_one_category'.tr;
      isValid = false;
    } else {
      fieldErrors.remove('category');
    }

    // ✅ Subcategory validation
    bool subCategoryRequired = false;
    for (final category in categoryProvider.selectedCategories) {
      final subCategories =
          subCategoryProvider.subCategoryFilterFun(category.id);
      if (subCategories.isNotEmpty) {
        subCategoryRequired = true;
        fieldErrors['subCategory'] = null;
        break;
      } else {
        fieldErrors['subCategory'] = null;
      }
    }

    if (subCategoryRequired) {
      if (selectedSubCategoryProvider.isEmpty) {
        fieldErrors['subCategory'] = 'select_at_least_one_subcategory'.tr;
        isValid = false;
      } else {
        fieldErrors['subCategory'] = null;
      }
    } else {
      fieldErrors['subCategory'] = null;
    }
    if (_emailVerified || _emailVerifiedLator) {
      fieldErrors.remove('otp');
      fieldErrors['otp'] = null;
    } else {
      fieldErrors['otp'] = _emailTextFieldVisible
          ? 'Please verify email or click Verify Later'
          : 'enter_valid_otp'.tr;
      isValid = false;
    }

    notifyListeners(); // ✅ Only call this if inside a ChangeNotifier
    return isValid;
  }

// --------Remove Text field error
  UpdateFlowProvider() {
    _setupListeners();
  }

// Setup listeners for clearing error when fields change
  void _setupListeners() {
    _addClearListener(businessNameController, 'businessName');
    _addClearListener(personNameController, 'personName');
    _addClearListener(businessEmailController, 'email');
    _addClearListener(businessPhoneController, 'phone');
    _addClearListener(pincodeController, 'pincode');
    _addClearListener(stateController, 'state');
    _addClearListener(cityController, 'city');
    _addClearListener(houseNoController, 'house');
    _addClearListener(roadNameController, 'road');
    _addClearListener(descController, 'description');
    _addClearListener(businesswhatAppController, 'whatapp');
    _addClearListener(businessCategoryController, 'category');
  }

// Listen for text changes and clear field errors
  void _addClearListener(TextEditingController controller, String key) {
    controller.addListener(() {
      if (fieldErrors[key] != null) {
        fieldErrors.remove(key);
        notifyListeners();
      }
    });
  }

// Clear a specific field error
  void clearFieldError(String key) {
    if (fieldErrors.containsKey(key)) {
      fieldErrors.remove(key);
      notifyListeners();
    }
  }

  // ------------------------------

  List<Map<String, dynamic>> products = []; // List to store products

  // Method to add a produt
  void addProduct({
    required String productName,
    required String productDescription,
    required String productPrice,
    required String productDiscount,
    required String productImagePath,
  }) {
    products.add({
      'name': productName,
      'description': productDescription,
      'price': productPrice,
      'discount': productDiscount,
      'image': productImagePath,
    });

    notifyListeners();
  }

  XFile? productImage;

  void setProductImage(XFile image) {
    productImage = image;
    notifyListeners();
  }

  void removesetProductImage() {
    productImage = null;
    notifyListeners();
  }

  void removeProduct(int index) {
    products.removeAt(index);
    notifyListeners();
  }

  List<Map<String, String>> selectedServices = [];

  void addService({required String serviceName, required String serviceFee}) {
    selectedServices.insert(0, {
      // 👈 Insert at Top
      'name': serviceName,
      'fee': serviceFee,
    });
    notifyListeners();
  }

  void removeService(String serviceName) {
    selectedServices.removeWhere((service) => service['name'] == serviceName);
    notifyListeners();
  }

  List<XFile> selectedImages = []; // Multiple Business Photos
  XFile? logoImage; // Single Logo
  XFile? brochureFile; // Single Brochure

  void addImage(XFile image) {
    selectedImages.add(image);
    notifyListeners();
  }

  void removeImage(XFile image) {
    selectedImages.remove(image);
    notifyListeners();
  }

  void setLogo(XFile image) {
    logoImage = image;
    notifyListeners();
  }

  void removeLogo() {
    logoImage = null;
    notifyListeners();
  }

  void setBrochure(XFile file) {
    brochureFile = file;
    notifyListeners();
  }

  void removeBrochure() {
    brochureFile = null;
    notifyListeners();
  }

  String timeMode = 'custom'; // 'custom' or '24hours'

  Map<String, Map<String, dynamic>> businessHours = {
    for (var day in [
      "Monday",
      "Tuesday",
      "Wednesday",
      "Thursday",
      "Friday",
      "Saturday"
    ])
      day: {
        "isOpen": true,
        "open": const TimeOfDay(hour: 9, minute: 0),
        "close": const TimeOfDay(hour: 22, minute: 0),
      },
    "Sunday": {
      "isOpen": false,
      "open": null,
      "close": null,
    },
  };

  void setTimeMode(String mode) {
    timeMode = mode;
    notifyListeners();
  }

  void toggleDayStatus(String day, bool isOpen) {
    businessHours[day]?["isOpen"] = isOpen;
    if (!isOpen) {
      businessHours[day]?["open"] = null;
      businessHours[day]?["close"] = null;
    } else {
      businessHours[day]?["open"] = const TimeOfDay(hour: 9, minute: 0);
      businessHours[day]?["close"] = const TimeOfDay(hour: 22, minute: 0);
    }
    notifyListeners();
  }

  void updateBusinessHour(String day, String type, TimeOfDay time) {
    if (businessHours.containsKey(day) && (type == "open" || type == "close")) {
      businessHours[day]?[type] = time;
      notifyListeners();
    }
  }

  void setBusinessTimingFromModel(BusinessTiming model) {
    // Checking whether the business uses custom hours or 24-hour time.
    timeMode = model.customTime == '1' ? '24hours' : 'custom';

    businessHours = {
      "Monday": {
        "isOpen": model.monStatus == "Open", // Check if it's Open
        "open": _parseTime(model.monOpen),
        "close": _parseTime(model.monClose),
      },
      "Tuesday": {
        "isOpen": model.tueStatus == "Open", // Check if it's Open
        "open": _parseTime(model.tueOpen),
        "close": _parseTime(model.tueClose),
      },
      "Wednesday": {
        "isOpen": model.wedStatus == "Open", // Check if it's Open
        "open": _parseTime(model.wedOpen),
        "close": _parseTime(model.wedClose),
      },
      "Thursday": {
        "isOpen": model.thurStatus == "Open", // Check if it's Open
        "open": _parseTime(model.thurOpen),
        "close": _parseTime(model.thurClose),
      },
      "Friday": {
        "isOpen": model.friStatus == "Open", // Check if it's Open
        "open": _parseTime(model.friOpen),
        "close": _parseTime(model.friClose),
      },
      "Saturday": {
        "isOpen": model.satStatus == "Open", // Check if it's Open
        "open": _parseTime(model.satOpen),
        "close": _parseTime(model.satClose),
      },
      "Sunday": {
        "isOpen": model.sunStatus == "Open", // Check if it's Open
        "open": _parseTime(model.sunOpen),
        "close": _parseTime(model.sunClose),
      },
    };

    notifyListeners();
  }

  void initializeDefaultBusinessHours() {
    for (var day in [
      "Monday",
      "Tuesday",
      "Wednesday",
      "Thursday",
      "Friday",
      "Saturday",
    ]) {
      if (timeMode == 'custom') {
        businessHours[day] = {
          "isOpen": true,
          "open": const TimeOfDay(hour: 9, minute: 0),
          "close": const TimeOfDay(hour: 22, minute: 0),
        };
      } else if (timeMode == '24hours') {
        businessHours[day] = {
          "isOpen": true,
          "open": const TimeOfDay(hour: 0, minute: 0),
          "close": const TimeOfDay(hour: 23, minute: 59),
        };
      }
    }

    // Sunday always closed
    businessHours["Sunday"] = {
      "isOpen": false,
      "open": null,
      "close": null,
    };

    notifyListeners();
  }

  TimeOfDay? _parseTime(String? time) {
    if (time == null || time.isEmpty) {
      return null; // Return null if time is empty or null
    }
    try {
      final parts = time.split(":");
      final hour = int.tryParse(parts[0]) ?? 0;
      final minute = int.tryParse(parts[1]) ?? 0;
      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return null; // Return null if there's an error in parsing the time
    }
  }

  int _step = 2;
  String _name = '';
  String _address = '';
  String _pictureUrl = '';

  int get step => _step;
  String get name => _name;
  String get address => _address;
  String get pictureUrl => _pictureUrl;

  List<String> get steps => [
        "businessInfo".tr,
        "openingHour".tr,
        "profilePhoto".tr,
        "services1".tr,
        "submit".tr
      ];

  void nextStep() {
    if (_step < steps.length - 1) {
      _step++;
      notifyListeners();
    }
  }

  void previousStep() {
    if (_step > 0) {
      _step--;
      notifyListeners();
    }
  }

  void goToStep(int targetStep) {
    if (targetStep >= 0 && targetStep < steps.length) {
      _step = targetStep;
      notifyListeners();
    }
  }

  void updateName(String name) {
    _name = name;
    notifyListeners();
  }

  void updateAddress(String address) {
    _address = address;
    notifyListeners();
  }

  void updatePicture(String pictureUrl) {
    _pictureUrl = pictureUrl;
    notifyListeners();
  }

  void jumpToStep(int index) {
    if (index <= _step) {
      _step = index;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    businessNameController.dispose();
    businessCategoryController.dispose();
    personNameController.dispose();
    businessEmailController.dispose();
    businessPhoneController.dispose();
    businesswhatAppController.dispose();
    pincodeController.dispose();
    stateController.dispose();
    cityController.dispose();
    houseNoController.dispose();
    roadNameController.dispose();
    estdController.dispose();
    tagLineController.dispose();
    descController.dispose();
    webNameController.dispose();
    businessServicesController.dispose();
    businessFeeController.dispose();
    businessProductNameController.dispose();
    businessProductDescController.dispose();
    businessProductDiscountController.dispose();
    businessProductFeeController.dispose();
    emailOtpController.dispose();
    super.dispose();
  }
}

class TabProvider extends ChangeNotifier {
  int _selectedTabIndex = 0;
  final PageController pageController = PageController();

  int get selectedTabIndex => _selectedTabIndex;

  void setTabIndex(int index) {
    _selectedTabIndex = index;
    pageController.animateToPage(
      index,
      duration: Duration(seconds: 1),
      curve: Curves.easeOut,
    );
    notifyListeners();
  }

  void updateFromSwipe(int index) {
    _selectedTabIndex = index;
    notifyListeners();
  }

  void resetIndex() {
    _selectedTabIndex = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
}

class UpdateBannerProvider with ChangeNotifier {
  bool _showBanner = true;

  bool get showBanner => _showBanner;

  void hideBanner() {
    _showBanner = false;
    notifyListeners();
  }

  void showBannerAgain() {
    _showBanner = true;
    notifyListeners();
  }

//   ---------------Api Handle
}
