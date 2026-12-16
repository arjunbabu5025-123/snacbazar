import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:srankbazaar/UserRepository.dart';

class JobSeekerProfileProvider with ChangeNotifier {

// Image
  String? imagePath;

  // Error messages
  String? nameError;
  String? mobileError;
  String? stateError;
  String? districtError;

  void setImagePath(String path) {
    imagePath = path;
    notifyListeners();
  }

  /// ---------------- VALIDATIONS ----------------

  bool validateName() {
    if (nameController.text.trim().isEmpty) {
      nameError = 'full_name_required'.tr;
      notifyListeners();
      return false;
    }
    nameError = null;
    notifyListeners();
    return true;
  }

  bool validateMobile() {
    final mobile = mobileController.text.trim();
    if (mobile.isEmpty) {
      mobileError = 'mobile_required'.tr;
      notifyListeners();
      return false;
    }
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(mobile)) {
      mobileError = 'mobile_invalid'.tr;
      notifyListeners();
      return false;
    }
    mobileError = null;
    notifyListeners();
    return true;
  }

  bool validateState() {
    if (preferredStateController.text.trim().isEmpty) {
      stateError = 'state_is_required'.tr;
      notifyListeners();
      return false;
    }
    stateError = null;
    notifyListeners();
    return true;
  }

  bool validateDistrict() {
    if (preferredDistrictController.text.trim().isEmpty) {
      districtError = 'district_required'.tr;
      notifyListeners();
      return false;
    }
    districtError = null;
    notifyListeners();
    return true;
  }

  /// Validate all at once
  bool validateAll() {
    final nameValid = validateName();
    final mobileValid = validateMobile();
    final stateValid = validateState();
    final districtValid = validateDistrict();

    return nameValid && mobileValid && stateValid && districtValid;
  }

  void profileclear() {
    nameController.clear();
    mobileController.clear();
    preferredStateController.clear();
    preferredDistrictController.clear();
    imagePath = null;

    nameError = null;
    mobileError = null;
    stateError = null;
    districtError = null;

    notifyListeners();
  }

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    userEmailController.dispose();
    dobController.dispose();
    languageController.dispose();
    otherLanguageController.dispose();
    aboutController.dispose();
    houseNoController.dispose();
    roadNameController.dispose();
    preferredStateController.dispose();
    preferredDistrictController.dispose();
    experienceController.dispose();
    jobTitleController.dispose();
    companyNameController.dispose();
    salaryController.dispose();
    skilssController.dispose();
    descController.dispose();
    businessServicesController.dispose();
    businessFeeController.dispose();
    businessProductNameController.dispose();
    businessProductDescController.dispose();
    businessProductDiscountController.dispose();
    businessProductFeeController.dispose();
    super.dispose();
  }
  bool validateEmailField() {
    final email = userEmailController.text.trim();

    if (email.isEmpty) {
      fieldErrors['email'] = 'email_required'.tr;
      notifyListeners();
      return false;
    }

    final emailRegex = RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    );

    if (!emailRegex.hasMatch(email)) {
      fieldErrors['email'] = 'email_invalid'.tr;
      notifyListeners();
      return false;
    }

    fieldErrors.remove('email');
    notifyListeners();
    return true;
  }

  // =======================
  // GENDER STATE
  // =======================
  String? _selectedGender;
  String? _errorMessGender;
  bool _validateGender = false;

  String? get selectedGender => _selectedGender;
  String? get errorMessGender => _errorMessGender;
  bool get validateGender => _validateGender;

  // =======================
  // DOB STATE
  // =======================
  String? _errorMessDOB;
  bool _validateDOB = false;

  String? get errorMessDOB => _errorMessDOB;
  bool get validateDOB => _validateDOB;

  // =======================
  // INITIAL DATA FROM API
  // =======================
  void setInitialData({
    String? email,
    String? gender,
    String? dob,
  }) {

    if (email != null) { userEmailController.text = email; }

    // DOB
    if (dob != null && dob != '0000-00-00') {
      dobController.text = dob;
    } else {
      dobController.text = '';
    }

    // Gender
    if (gender != null && gender.isNotEmpty) {
      _selectedGender = gender;
    } else {
      _selectedGender = null;
    }

    notifyListeners();
  }

  // =======================
  // GENDER SELECT
  // =======================
  void toggleGender(String gender) {
    _selectedGender = gender;
    _errorMessGender = null;
    _validateGender = false;
    notifyListeners();
  }

  // =======================
  // GENDER VALIDATION
  // =======================
  bool validateGenderField() {
    if (_selectedGender == null || _selectedGender!.isEmpty) {
      _errorMessGender = 'gender_required'.tr;
      _validateGender = true;
      notifyListeners();
      return false;
    }

    _errorMessGender = null;
    _validateGender = false;
    notifyListeners();
    return true;
  }

  // =======================
  // DOB VALIDATION
  // =======================
  bool validateDOBField() {
    final dob = dobController.text.trim();

    if (dob.isEmpty) {
      _errorMessDOB = 'dob_required'.tr;
      _validateDOB = true;
      notifyListeners();
      return false;
    }

    // Format check
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(dob)) {
      _errorMessDOB = 'dob_format_invalid'.tr;
      _validateDOB = true;
      notifyListeners();
      return false;
    }

    // Fake API date
    if (dob == '0000-00-00') {
      _errorMessDOB = 'dob_invalid'.tr;
      _validateDOB = true;
      notifyListeners();
      return false;
    }

    // Real date check
    try {
      DateTime.parse(dob);
    } catch (e) {
      _errorMessDOB = 'dob_invalid_date'.tr;
      _validateDOB = true;
      notifyListeners();
      return false;
    }

    _errorMessDOB = null;
    _validateDOB = false;
    notifyListeners();
    return true;
  }

  // =======================
  // FORM VALIDATION
  // =======================
  bool validateProfileForm() {
    bool genderValid = validateGenderField();
    bool dobValid = validateDOBField();

    return genderValid && dobValid;
  }

  // =======================
  // CLEAR (optional)
  // =======================
  void clearGenderDob() {
    _selectedGender = null;
    _errorMessGender = null;
    _validateGender = false;

    dobController.clear();
    _errorMessDOB = null;
    _validateDOB = false;

    notifyListeners();
  }


  String? _jobAbout;

  /// Getter for jobAbout
  String? get jobAbout => _jobAbout;

  /// Initialize jobAbout from SharedPreferences
  Future<void> loadJobAbout() async {
    _jobAbout = UserRepository.getJobAbout();
    notifyListeners();
  }

  /// Set jobAbout both locally and in SharedPreferences
  Future<void> setJobAbout(String step) async {
    await UserRepository.setJobAbout(step);
    _jobAbout = step;
    notifyListeners();
  }

  // String? _imagePath;

  // String? get imagePath => _imagePath;
  //
  // void setImagePath(String? path) {
  //   _imagePath = path;
  //   notifyListeners();
  // }

  // void clearImage() {
  //   _imagePath = null;
  //   notifyListeners();
  // }

  String? _resumeName;
  String? _resumePath;

  String? get resumeName => _resumeName;
  String? get resumePath => _resumePath;

  void setResume(String name, String path) {
    _resumeName = name;
    _resumePath = path;
    notifyListeners();
  }

  void clearResume() {
    _resumeName = null;
    _resumePath = null;
    notifyListeners();
  }

  final List<String> educationOptions = [
    'Uneducated',
    'Below 10th',
    '10th Pass',
    '12th pass',
    'Under Graduate',
    'Post Graduate',
  ];
  String? educationStatus;

  void seteducationStatusStatus(String? value) {
    educationStatus = value;
    notifyListeners();
  }


  String? _errorEducation;

  String? get errorEducation => _errorEducation;

  bool validateEducationField() {
    if (educationStatus == null || educationStatus!.isEmpty) {
      _errorEducation = "education_required".tr;
      notifyListeners();
      return false;
    }

    _errorEducation = null;
    notifyListeners();
    return true;
  }




  List<String> _selectedSkills = [];

  List<String> get selectedSkills => _selectedSkills;

  void toggleSkill(String skill) {
    if (_selectedSkills.contains(skill)) {
      _selectedSkills.remove(skill);
    } else {
      _selectedSkills.add(skill);
    }
    notifyListeners();
  }

  void setSkills(List<String> skills) {
    _selectedSkills = skills;
    notifyListeners();
  }

  void removeSkill(String skill) {
    _selectedSkills.remove(skill);
    notifyListeners();
  }

  void clearSkills() {
    _selectedSkills.clear();
    notifyListeners();
  }

  final List<String> expertOptions = ['Yes', 'No'];
  String? expertStatus = 'No';

  void setexpertStatusStatus(String? value) {
    expertStatus = value;
    notifyListeners();
  }

  final List<String> workingOptions = ['Yes', 'No'];
  String? currentWorkingStatus;

  void setCurrentWorkingStatus(String? value) {
    currentWorkingStatus = value;
    notifyListeners();
  }

  // Basic Info
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final userEmailController = TextEditingController();
  final dobController = TextEditingController();
  final languageController = TextEditingController();
  final otherLanguageController = TextEditingController();
  final aboutController = TextEditingController();

  // Address Info (previously missing)
  final houseNoController = TextEditingController();
  final roadNameController = TextEditingController();

  // Preferred Location
  final preferredStateController = TextEditingController();
  final preferredDistrictController = TextEditingController();

  // Work Info
  final experienceController = TextEditingController();
  final jobTitleController = TextEditingController();
  final companyNameController = TextEditingController();
  final salaryController = TextEditingController();
  final skilssController = TextEditingController();
  final descController = TextEditingController();

  // Business/Product Info (optional)
  final businessServicesController = TextEditingController();
  final businessFeeController = TextEditingController();
  final businessProductNameController = TextEditingController();
  final businessProductDescController = TextEditingController();
  final businessProductDiscountController = TextEditingController();
  final businessProductFeeController = TextEditingController();


  Map<String, String?> fieldErrors = {};

  // ---------------- VALIDATION ----------------
  bool validateBusinessForm(bool checked) {
    bool isValid = true;
    fieldErrors.clear();

    void check(TextEditingController controller, String key, String message) {
      if (controller.text.trim().isEmpty) {
        fieldErrors[key] = message;
        isValid = false;
      } else {
        fieldErrors.remove(key);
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

    if (checked) {
      check(nameController, 'businessName', 'business_name_required'.tr);
      checkEmail(userEmailController, 'email', 'valid_a_Email'.tr);
      check(dobController, 'dob', 'dob_business_required'.tr);
      check(languageController, 'pincode', 'pincode_required'.tr);
      check(otherLanguageController, 'state', 'state_business_required'.tr);
      check(aboutController, 'city', 'city_is_required'.tr);
      check(houseNoController, 'house', 'house_required'.tr);
      check(roadNameController, 'road', 'road_required'.tr);
      check(descController, 'description', 'description_required'.tr);
    }

    notifyListeners();
    return isValid;
  }

  // ---------------- LISTENERS TO CLEAR ERRORS ----------------
  void init() {
    _setupListeners();
  }

  void _setupListeners() {
    _addClearListener(nameController, 'businessName');
    _addClearListener(userEmailController, 'email');
    _addClearListener(languageController, 'pincode');
    _addClearListener(otherLanguageController, 'state');
    _addClearListener(aboutController, 'city');
    _addClearListener(houseNoController, 'house');
    _addClearListener(roadNameController, 'road');
    _addClearListener(descController, 'description');
    _addClearListener(dobController, 'whatapp');
  }

  void _addClearListener(TextEditingController controller, String key) {
    controller.addListener(() {
      if (fieldErrors.containsKey(key)) {
        fieldErrors.remove(key);
        notifyListeners();
      }
    });
  }

  void clearFieldError(String key) {
    if (fieldErrors.containsKey(key)) {
      fieldErrors.remove(key);
      notifyListeners();
    }
  }


  String? languageError;
  String? otherLanguageError;

  /// Validate both fields
  bool validateLanguageField() {
    bool isValid = true;

    // Language validation
    if (languageController.text.trim().isEmpty) {
      languageError = 'language_required'.tr;
      isValid = false;
    } else {
      languageError = null;
    }

    // Other language validation
    if (otherLanguageController.text.trim().isEmpty) {
      otherLanguageError = 'other_language_required'.tr;
      isValid = false;
    } else {
      otherLanguageError = null;
    }

    notifyListeners();
    return isValid;
  }

  /// Clear everything (optional)
  void clear() {
    languageController.clear();
    otherLanguageController.clear();
    languageError = null;
    otherLanguageError = null;
    notifyListeners();
  }



  String? aboutError;

  bool aboutLanguageField() {
    bool isValid = true;

    // Language validation
    if (aboutController.text.trim().isEmpty) {
      aboutError = 'about_required'.tr;
      isValid = false;
    } else {
      aboutError = null;
    }
    notifyListeners();
    return isValid;
  }


  // ❌ Error messages
  String? experienceError;
  String? companyNameError;
  String? jobTitleError;
  String? salaryError;

  bool validateExperienceSection() {
    bool isValid = true;

    // Total Experience
    if (experienceController.text.trim().isEmpty) {
      experienceError = 'experience_required'.tr;
      isValid = false;
    } else {
      experienceError = null;
    }

    // Company Name
    if (companyNameController.text.trim().isEmpty) {
      companyNameError = 'company_name_required'.tr;
      isValid = false;
    } else {
      companyNameError = null;
    }

    // Job Title
    if (jobTitleController.text.trim().isEmpty) {
      jobTitleError = 'job_title_required'.tr;
      isValid = false;
    } else {
      jobTitleError = null;
    }

    // Salary (optional but numeric)
    if (salaryController.text.isNotEmpty &&
        int.tryParse(salaryController.text) == null) {
      salaryError = 'salary_invalid'.tr;
      isValid = false;
    } else {
      salaryError = null;
    }

    notifyListeners();
    return isValid;
  }



  String? resumeError;

  bool validateResume() {
    if (resumePath == null || resumePath!.isEmpty) {
      resumeError = 'resume_required';
      notifyListeners();
      return false;
    }

    resumeError = null;
    notifyListeners();
    return true;
  }

  void clearResumeError() {
    resumeError = null;
    notifyListeners();
  }
}


