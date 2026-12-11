import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import '../../SrankBazaar.dart';
import 'Model/JobHiringModel.dart';

class JobProfileProvider with ChangeNotifier {
  // === Controllers ===
  final TextEditingController jobTitleController = TextEditingController();
  final TextEditingController minSalaryController = TextEditingController();
  final TextEditingController maxSalaryController = TextEditingController();
  final TextEditingController incentiveController = TextEditingController();
  final TextEditingController otherPerkController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController whatsappController = TextEditingController();
  final TextEditingController facebookController =
      TextEditingController(); // Optional
  final TextEditingController instagramController =
      TextEditingController(); // Optional
  final TextEditingController linkedinController =
      TextEditingController(); // Optional
  final TextEditingController twitterController =
      TextEditingController(); // Optional
  final TextEditingController youtubeController =
      TextEditingController(); // Optional
  final TextEditingController otherLanguageController = TextEditingController();

  final TextEditingController officeAddressController = TextEditingController();
  final TextEditingController experienceController = TextEditingController();
  final TextEditingController OpeningApplicationController =
      TextEditingController();
  final TextEditingController jobDescController = TextEditingController();
  final TextEditingController workingTimeController = TextEditingController();
  final TextEditingController interviewTimeController = TextEditingController();
  final TextEditingController chargesFeeController = TextEditingController();

  // ============About Your Company===================

  final TextEditingController officeNameController = TextEditingController();
  final TextEditingController contactPersonController = TextEditingController();
  final TextEditingController companyAddressController =
      TextEditingController();
  final TextEditingController companyUrlController = TextEditingController();

  List<JobModelHire> _jobModelHire = [];
  List<JobModelHire> get jobModelHire => _jobModelHire;

  Future<void> fetchJobHire() async {
    try {
      final response = await SrankBazaar.jobAddList();
      if (response != null && response.statusCode == 200) {
        final Map<String, dynamic> decoded = jsonDecode(response.body);

        if (decoded['status'] == true && decoded['data'] is List) {
          final List<dynamic> dataList = decoded['data'];
          _jobModelHire =
              dataList.map((item) => JobModelHire.fromJson(item)).toList();
        }

        notifyListeners();
      } else {
        debugPrint("Failed to load job data: ${response?.statusCode}");
      }
    } catch (e) {
      debugPrint("Error making the request: $e");
    }
  }

  List<String> _jobCategory = [];
  List<String> get jobCategory => _jobCategory;

  Future<void> fetchJobCategories() async {
    try {
      final response = await SrankBazaar.jobCategory();

      if (response != null && response.statusCode == 200) {
        final Map<String, dynamic> jsonMap = jsonDecode(response.body);
        final List<dynamic> data = jsonMap['data'];
        _jobCategory = data.whereType<String>().toList();
        notifyListeners();
      } else {
        debugPrint("❌ Failed to load job categories: ${response?.statusCode}");
      }
    } catch (e) {
      debugPrint("❌ Exception while fetching job categories: $e");
    }
  }

  String? _selectedJobCategory; // ✅ nullable
  String? get selectedJobCategory => _selectedJobCategory;

  void setSelectedJobCategory(String value) {
    _selectedJobCategory = value;
    notifyListeners();
  }

  void clearJobCategories() {
    _selectedJobCategory = null; // ✅ clear selection
    notifyListeners();
  }

  void clearTextField() {
    jobTitleController.clear();
    minSalaryController.clear();
    maxSalaryController.clear();
    incentiveController.clear();
    otherPerkController.clear();
    emailController.clear();
    phoneController.clear();
    whatsappController.clear();
    facebookController.clear(); // Optional
    instagramController.clear(); // Optional
    linkedinController.clear(); // Optional
    twitterController.clear(); // Optional
    youtubeController.clear(); // Optional
    otherLanguageController.clear();

    officeAddressController.clear();
    experienceController.clear();
    OpeningApplicationController.clear();
    jobDescController.clear();
    workingTimeController.clear();
    interviewTimeController.clear();
    chargesFeeController.clear();

    // ============About Your Company===================

    officeNameController.clear();
    contactPersonController.clear();
    companyAddressController.clear();
    companyUrlController.clear();
    clearJobCategories();
    clearJobType();
    resetShiftTypes();
    clearWorkType();
    clearPayType();
    clearPerks();
    removeExperienceType();
    removeQualification();
    removeGender();
    removeLanguages();
    removeContactTypes();
    clearSkills();
    clearApplicationDeadline();
  }

  // === Error Fields ===
  String? jobTitleError;
  String? minSalaryError;
  String? maxSalaryError;
  String? incentiveError;
  String? emailError;
  String? phoneError;
  String? whatsappError;
  String? otherLanguageError;

  String? officeAddressError;
  bool _validateofficeAddressError = false;

  String? jobDescError;
  bool _validatejobDscError = false;

  String? workTimeError;
  bool _validateworkTimeError = false;

  String? interViewTimeError;
  bool _validateInterViewTimeError = false;

  String? compoanyNameError;
  bool _validateCompoanyNameError = false;

  String? contactPersonError;
  bool _validateContactPersonError = false;

  String? companyAddressError;
  final bool _validatecompanyAddressError = false;

  bool _validateJobCategory = false;
  bool get validateJobCategory => _validateJobCategory;

  void validateJobCategoryFun() {
    if (selectedJobCategory != null) {
      _validateJobCategory = false;
    } else {
      _validateJobCategory = true;
    }
    notifyListeners();
  }

  String? get companyAddressErrorMess => companyAddressError;
  bool get validatecompanyAddressError => _validatecompanyAddressError;
  void _validatecompanyAddressFun() {
    companyAddressError = companyAddressController.text.trim().isEmpty
        ? "error_company_address_empty".tr
        : null;
    notifyListeners();
  }

  String? get officeAddressErrormess => officeAddressError;
  bool get validateofficeAddressError => _validateofficeAddressError;
  void _onOfficeAddressChanged() {
    officeAddressError = officeAddressController.text.trim().isEmpty
        ? "error_office_address_empty".tr
        : null;
    notifyListeners();
  }

  String? get jobDescErrorMess => jobDescError;
  bool get validatejobDscError => _validatejobDscError;
  void _jobDescErrorMessFun() {
    jobDescError = jobDescController.text.trim().isEmpty
        ? "error_job_desc_empty".tr
        : null;
    notifyListeners();
  }

  String? get workTimeErrorMess => workTimeError;
  bool get validateworkTimeError => _validateworkTimeError;
  void _workTimeErrorFun() {
    workTimeError = workingTimeController.text.trim().isEmpty
        ? "error_working_time_empty".tr
        : null;
    notifyListeners();
  }

  String? get interViewTimeErrorMess => interViewTimeError;
  bool get validateInterViewTimeError => _validateInterViewTimeError;
  void _interViewTimeErrorFun() {
    interViewTimeError = interviewTimeController.text.trim().isEmpty
        ? "error_interview_time_empty".tr
        : null;
    notifyListeners();
  }

  String? get compoanyNameErrorMess => compoanyNameError;
  bool get validateCompoanyNameError => _validateCompoanyNameError;
  void _companyNameErrorFun() {
    compoanyNameError = officeNameController.text.trim().isEmpty
        ? "error_office_address_empty".tr
        : null;
    notifyListeners();
  }

  String? get contactPersonErrorMess => contactPersonError;
  bool get validateContactPersonError => _validateContactPersonError;
  void _contactPersonErrorFun() {
    contactPersonError = contactPersonController.text.trim().isEmpty
        ? "error_contact_person_empty".tr
        : null;
    notifyListeners();
  }

  // === Job Title Validation ===
  void _onJobTitleChanged() {
    jobTitleError = jobTitleController.text.trim().isEmpty
        ? "error_job_title_empty".tr
        : null;
    notifyListeners();
  }

  // === Email Validation ===
  void _validateEmail() {
    final email = emailController.text.trim();
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    emailError = email.isEmpty
        ? "error_email_required".tr
        : !emailRegex.hasMatch(email)
            ? "error_email_invalid".tr
            : null;
  }

  // === Phone Validation ===
  void _validatePhone() {
    final phone = phoneController.text.trim();
    phoneError = phone.isEmpty
        ? "error_phone_required".tr
        : phone.length != 10
            ? "error_phone_invalid".tr
            : null;
  }

  // === WhatsApp Validation ===
  void _validateWhatsapp() {
    final whatsapp = whatsappController.text.trim();
    whatsappError = whatsapp.isEmpty
        ? "error_whatsapp_required".tr
        : whatsapp.length != 10
            ? "error_whatsapp_invalid".tr
            : null;
  }

  // === Salary Validation ===
  void _validateSalaryFields() {
    minSalaryError = null;
    maxSalaryError = null;
    incentiveError = null;

    if (_selectedPayType == "Fixed Only" ||
        _selectedPayType == "Fixed + Incentive") {
      if (minSalaryController.text.trim().isEmpty) {
        minSalaryError = "error_min_salary_required".tr;
      }
      if (maxSalaryController.text.trim().isEmpty) {
        maxSalaryError = "error_max_salary_required".tr;
      }
    }

    if (_selectedPayType == "Incentive" ||
        _selectedPayType == "Fixed + Incentive") {
      if (incentiveController.text.trim().isEmpty) {
        incentiveError = "error_incentive_required".tr;
      }
    }

    if (_selectedExperienceType == "Expericed") {
      if (incentiveController.text.trim().isEmpty) {
        incentiveError = "error_incentive_experienced".tr;
      }
    }
  }

  // === Contact Validation Trigger ===
  void validateContactFields() {
    _validateContact = true;
    _validateEmail();
    _validatePhone();
    _validateWhatsapp();
    notifyListeners();
  }

  // === Final Validation ===
  bool validateAllFields() {
    validateContactFields();
    _onJobTitleChanged();
    _validateEmail();
    _validatePhone();
    _validateWhatsapp();
    _validateSalaryFields();
    _validateQualification = true;
    _validateShift = true;
    _validateJobType = true;
    _validateWorkType = true;
    _validatePayType = true;
    _validateExperience = true;
    _validatePerks = true;
    _validateGender = true;
    _validateLanguages = true;
    _validateContact = true;
    _validateDeadline = true;
    triggerLanguageValidation();
    _onOfficeAddressChanged();
    _validateofficeAddressError = true;
    _jobDescErrorMessFun();
    _validatejobDscError = true;
    _workTimeErrorFun();
    _validateworkTimeError = true;
    _interViewTimeErrorFun();
    _validateInterViewTimeError = true;
    _companyNameErrorFun();
    _validateCompoanyNameError = true;
    _contactPersonErrorFun();
    _validateContactPersonError = true;
    _validatecompanyAddressFun();
    _validateContactPersonError = true;
    validateJobCategoryFun();

    notifyListeners();

    return jobTitleError == null &&
        emailError == null &&
        phoneError == null &&
        whatsappError == null &&
        minSalaryError == null &&
        maxSalaryError == null &&
        incentiveError == null &&
        _selectedShiftTypes.isNotEmpty &&
        _selectedJobType != null &&
        _selectedWorkType != null &&
        _selectedPayType != null &&
        _selectedQualification != null &&
        _selectedGender != null &&
        _selectedLanguages.isNotEmpty &&
        otherLanguageError == null &&
        _selectedContactTypes.isNotEmpty &&
        _applicationDeadline != null &&
        officeAddressError == null &&
        jobDescError == null &&
        workTimeError == null &&
        interViewTimeError == null &&
        compoanyNameError == null &&
        contactPersonError == null &&
        companyAddressError == null &&
        _selectedJobCategory != null;
  }

  // === Dispose Controllers ===
  void disposeControllers() {
    jobTitleController.dispose();
    minSalaryController.dispose();
    maxSalaryController.dispose();
    incentiveController.dispose();
    otherPerkController.dispose();
    emailController.dispose();
    phoneController.dispose();
    whatsappController.dispose();
    facebookController.dispose();
    instagramController.dispose();
    linkedinController.dispose();
    otherLanguageController.dispose();
  }

  // === Social Media Toggle ===
  bool _socailMedia = false;
  bool get socailMedia => _socailMedia;
  void socailMediaFun(bool value) {
    _socailMedia = value;
    notifyListeners();
  }

  // === Consultancy Fee Toggle ===
  bool _consuyancyFee = false;
  bool get consuyancyFee => _consuyancyFee;
  void consuyancyFeeFunc(bool value) {
    _consuyancyFee = value;
    notifyListeners();
  }

  // === Application Deadline ===
  DateTime? _applicationDeadline;
  bool _validateDeadline = false;

  DateTime? get applicationDeadline => _applicationDeadline;
  bool get validateDeadline => _validateDeadline;

  void setApplicationDeadline(DateTime date) {
    _applicationDeadline = date;
    notifyListeners();
  }

  String? get applicationDeadlineError {
    if (_validateDeadline && _applicationDeadline == null) {
      return 'error_deadline_required'.tr;
    }
    return null;
  }

  void triggerDeadlineValidation() {
    _validateDeadline = true;
    notifyListeners();
  }

  void clearApplicationDeadline() {
    _applicationDeadline = null;
    _validateDeadline = false; // also clear validation flag
    notifyListeners();
  }

  // === Contact Types ===
  List<String> _selectedContactTypes = [];
  bool _validateContact = false;

  List<String> get selectedContactTypes => _selectedContactTypes;
  bool get validateContact => _validateContact;

// ✅ Toggle single contact type
  void toggleContactType(String type) {
    if (_selectedContactTypes.contains(type)) {
      _selectedContactTypes.remove(type);
    } else {
      _selectedContactTypes.add(type);
    }
    notifyListeners();
  }

// ✅ Set multiple contact types (e.g., from saved data or API)
  void setContactTypes(List<String> types) {
    _selectedContactTypes = types;
    notifyListeners();
  }

// ✅ Remove all selected contact types (form reset)
  void removeContactTypes() {
    _selectedContactTypes.clear();
    notifyListeners();
  }

// ✅ Show error if none selected and validation triggered
  String? get contactTypeError {
    if (_validateContact && _selectedContactTypes.isEmpty) {
      return "error_contact_type_required".tr;
    }
    return null;
  }

// ✅ Trigger validation check
  void triggerContactValidation() {
    _validateContact = true;
    notifyListeners();
  }

  // === Skills ===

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

  // === Known Languages ===
  List<String> _selectedLanguages = [];
  bool _validateLanguages = false;

  List<String> get selectedLanguages => _selectedLanguages;
  bool get validateLanguages => _validateLanguages;

// ✅ Toggle single language selection (add/remove)
  void toggleLanguage(String lang) {
    if (_selectedLanguages.contains(lang)) {
      _selectedLanguages.remove(lang);
      if (lang == "Other") {
        otherLanguageController.clear();
        otherLanguageError = null;
      }
    } else {
      _selectedLanguages.add(lang);
    }
    notifyListeners();
  }

// ✅ Set full list of languages (e.g., from API or saved form)
  void setLanguages(List<String> langs, {String? otherValue}) {
    _selectedLanguages = langs;
    if (langs.contains("Other") && otherValue != null) {
      otherLanguageController.text = otherValue;
    }
    notifyListeners();
  }

// ✅ Clear all selected languages (form reset)
  void removeLanguages() {
    _selectedLanguages.clear();
    otherLanguageController.clear();
    otherLanguageError = null;
    notifyListeners();
  }

// ✅ Trigger validation on submit
  void triggerLanguageValidation() {
    _validateLanguages = true;

    if (_selectedLanguages.contains("Other")) {
      if (otherLanguageController.text.trim().isEmpty) {
        otherLanguageError = "error_other_language_required".tr;
      } else {
        otherLanguageError = null;
      }
    } else {
      otherLanguageError = null;
    }

    notifyListeners();
  }

// ✅ Error getter
  String? get languageError {
    if (_validateLanguages && _selectedLanguages.isEmpty) {
      return "error_language_required".tr;
    }
    return null;
  }

  // === Gender ===
  String? _selectedGender;
  bool _validateGender = false;

  String? get selectedGender => _selectedGender;
  bool get validateGender => _validateGender;

// ✅ Toggle gender (for radio-like selection)
  void toggleGender(String gender) {
    _selectedGender = _selectedGender == gender ? null : gender;
    notifyListeners();
  }

// ✅ Set gender directly (e.g., from API or saved data)
  void setGender(String gender) {
    _selectedGender = gender;
    notifyListeners();
  }

// ✅ Remove gender (e.g., on reset)
  void removeGender() {
    _selectedGender = null;
    notifyListeners();
  }

// ✅ Getter for error message if validation fails
  String? get genderError {
    if (_validateGender && _selectedGender == null) {
      return "error_gender_required".tr;
    }
    return null;
  }

// ✅ Trigger gender validation (usually on form submit)
  void triggerGenderValidation() {
    _validateGender = true;
    notifyListeners();
  }

  // === Qualification ===
  String? _selectedQualification;
  bool _validateQualification = false;

  String? get selectedQualification => _selectedQualification;
  bool get validateQualification => _validateQualification;

// ✅ Toggle selection (UI use case)
  void toggleQualification(String qualification) {
    _selectedQualification =
        _selectedQualification == qualification ? null : qualification;
    notifyListeners();
  }

// ✅ Set qualification explicitly (API/fill data)
  void setQualification(String qualification) {
    _selectedQualification = qualification;
    notifyListeners();
  }

// ✅ Remove qualification (reset case)
  void removeQualification() {
    _selectedQualification = null;
    notifyListeners();
  }

  String? get qualificationError {
    if (_validateQualification && _selectedQualification == null) {
      return "error_qualification_required".tr;
    }
    return null;
  }

// ✅ Trigger validation check
  void triggerQualificationValidation() {
    _validateQualification = true;
    notifyListeners();
  }

  // === Shift Types ===
  List<String> _selectedShiftTypes = [];
  bool _validateShift = false;

  List<String> get selectedShiftTypes => _selectedShiftTypes;
  bool get validateShift => _validateShift;

  void toggleShiftType(String type) {
    _selectedShiftTypes.contains(type)
        ? _selectedShiftTypes.remove(type)
        : _selectedShiftTypes.add(type);
    notifyListeners();
  }

  void setShiftTypes(List<String> types) {
    _selectedShiftTypes = types;
    notifyListeners();
  }

  void resetShiftTypes() {
    _selectedShiftTypes.clear();
    _validateShift = false;
    notifyListeners();
  }

  String? get shiftTypeError {
    if (_validateShift && _selectedShiftTypes.isEmpty) {
      return "error_shift_required".tr;
    }
    return null;
  }

  void triggerShiftValidation() {
    _validateShift = true;
    notifyListeners();
  }

  // === Pay Type ===
  String? _selectedPayType;
  bool _validatePayType = false;

  String? get selectedPayType => _selectedPayType;
  bool get validatePayType => _validatePayType;

  void togglePayType(String type) {
    _selectedPayType = _selectedPayType == type ? null : type;
    notifyListeners();
  }

  void setPayType(String? type) {
    _selectedPayType = type;
    notifyListeners();
  }

  void clearPayType() {
    _validatePayType = false;
    _selectedPayType = null;
    notifyListeners();
  }

  String? get payTypeError {
    if (_validatePayType && _selectedPayType == null) {
      return "error_pay_type_required".tr;
    }
    return null;
  }

  void triggerPayTypeValidation() {
    _validatePayType = true;
    notifyListeners();
  }

  // === Job Type ===
  String? _selectedJobType;
  bool _validateJobType = false;

  String? get selectedJobType => _selectedJobType;
  bool get validateJobType => _validateJobType;

  void toggleJobType(String type) {
    _selectedJobType = _selectedJobType == type ? null : type;
    notifyListeners();
  }

  void setJobType(String? type) {
    _selectedJobType = type;
    notifyListeners();
  }

  void clearJobType() {
    _selectedJobType = null;
    _validateJobType = false;
    notifyListeners();
  }

  String? get jobTypeError {
    if (_validateJobType && _selectedJobType == null) {
      return "error_job_type_required".tr;
    }
    return null;
  }

  void triggerJobTypeValidation() {
    _validateJobType = true;
    notifyListeners();
  }

  // === Work Type ===
  String? _selectedWorkType;
  bool _validateWorkType = false;

  String? get selectedWorkType => _selectedWorkType;
  bool get validateWorkType => _validateWorkType;

  void toggleWorkType(String type) {
    _selectedWorkType = _selectedWorkType == type ? null : type;
    notifyListeners();
  }

  void setWorkType(String? type) {
    _selectedWorkType = type;

    notifyListeners();
  }

  void clearWorkType() {
    _selectedWorkType = null;
    _validateWorkType = false;
    notifyListeners();
  }

  String? get workTypeError {
    if (_validateWorkType && _selectedWorkType == null) {
      return "error_work_type_required".tr;
    }
    return null;
  }

  // === Experience Type ===
  String? _selectedExperienceType;
  bool _validateExperience = false;

  String? get selectedExperienceType => _selectedExperienceType;

  bool get validateExperience => _validateExperience;

// ✅ Toggle karne wala method
  void toggleExperienceType(String type) {
    _selectedExperienceType = _selectedExperienceType == type ? null : type;
    notifyListeners();
  }

// ✅ Explicitly data set karne ke liye
  void setExperienceType(String type) {
    _selectedExperienceType = type;
    notifyListeners();
  }

  void removeExperienceType() {
    _selectedExperienceType = null;
    notifyListeners();
  }

// ✅ Error message for validation
  String? get experienceError {
    if (_validateExperience && _selectedExperienceType == null) {
      return "error_experience_required".tr;
    }
    return null;
  }

  // === Perks ===
  List<String> _selectedPerks = [];
  String? _otherPerk = '';
  bool _validatePerks = false;

  List<String> get selectedPerks => _selectedPerks;
  String? get otherPerk => _otherPerk;
  bool get validatePerks => _validatePerks;

  void togglePerk(String perk) {
    if (_selectedPerks.contains(perk)) {
      _selectedPerks.remove(perk);
      if (perk == "Other") {
        otherPerkController.clear();
        _otherPerk = '';
      }
    } else {
      _selectedPerks.add(perk);
    }
    notifyListeners();
  }

  void setPerks(List<String> perks, {String? other}) {
    _selectedPerks = List.from(perks);
    if (perks.contains("Other")) {
      _otherPerk = other ?? '';
      otherPerkController.text = _otherPerk!;
    } else {
      _otherPerk = '';
      otherPerkController.clear();
    }
    notifyListeners();
  }

  void clearPerks() {
    _selectedPerks.clear();
    _otherPerk = '';
    otherPerkController.clear();
    notifyListeners();
  }

  String? get perksError {
    if (_validatePerks && _selectedPerks.isEmpty) {
      return "error_perk_required".tr;
    }
    return null;
  }

  void triggerPerksValidation() {
    _validatePerks = true;
    notifyListeners();
  }

  void setOtherPerk(String value) {
    _otherPerk = value;
    notifyListeners();
  }
}
