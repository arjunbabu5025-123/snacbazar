import 'package:flutter/material.dart';

class Supportprovider with ChangeNotifier {
  final TextEditingController tittleController = TextEditingController();
  final TextEditingController descController = TextEditingController();

  Map<String, String?> fieldErrors = {};

  String? _businessType;
  bool _validateBusinessType = false;

  String? get businessType => _businessType;
  bool get validateBusinessType => _validateBusinessType;

  void setBusinessType(String? newValue) {
    _businessType = newValue;
    notifyListeners();
  }

  void triggerBusinessTypeValidation() {
    _validateBusinessType = true;
    notifyListeners();
  }

  void clearBusinessType() {
    _businessType = null;
    _validateBusinessType = false;
    notifyListeners();
  }

  String? get businessTypeError {
    if (_validateBusinessType && _businessType == null) {
      return "Please select business type";
    }
    return null;
  }

  List<Map<String, String>> get businessTypeList => [
        {"title": "Seller", "value": "Seller"},
        {"title": "Trader", "value": "Trader"},
        {"title": "Manufacturer", "value": "Manufacturer"},
        {"title": "Manufacturer/Trader", "value": "Manufacturer/Trader"},
        {"title": "Trader/Seller", "value": "Trader/Seller"},
        {"title": "Service Provider", "value": "Service Provider"},
      ];

  bool validateFields() {
    fieldErrors.clear();
    bool isValid = true;

    if (tittleController.text.trim().isEmpty) {
      fieldErrors['tittle'] = "Write Some Things";
      isValid = false;
    }

    if (descController.text.trim().isEmpty) {
      fieldErrors['dsc'] = "Write Some Things";
      isValid = false;
    }

    notifyListeners();
    return isValid;
  }

  bool validate() {
    bool isValid = true;
    if (_businessType == null) {
      _validateBusinessType = true;
      isValid = false;
    } else {
      _validateBusinessType = false;
    }
    notifyListeners();
    return isValid;
  }

  void clearError(String key) {
    if (fieldErrors.containsKey(key)) {
      fieldErrors.remove(key);
      notifyListeners();
    }
  }

  void clearAllFields() {
    tittleController.clear();
    descController.clear();
    clearBusinessType();
    notifyListeners();
  }

  @override
  void dispose() {
    tittleController.dispose();
    descController.dispose();
    super.dispose();
  }
}
