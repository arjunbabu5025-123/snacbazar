import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../Model/Static/StateModel.dart';

List<StateModel> _parseStatesResponseJson(String response) {
  final data = json.decode(response);
  return StatesResponse.fromJson(data).states;
}

class StateProvider with ChangeNotifier {
  List<StateModel> _states = [];
  String? _selectedState;
  String? _selectedDistrict;

  String? stateError;
  String? districtError;

  List<StateModel> get states => _states;
  String? get selectedState => _selectedState;
  String? get selectedDistrict => _selectedDistrict;

  // Return districts of selected state
  List<String> get districts {
    final state = _states.firstWhere(
      (element) => element.state == _selectedState,
      orElse: () => StateModel(state: '', districts: []),
    );
    return state.districts;
  }

  // Load states + districts JSON off the UI isolate
  Future<void> loadStatesFromAsset() async {
    if (_states.isNotEmpty) return;
    final String response =
        await rootBundle.loadString('assets/states-and-districts.json');
    _states = await compute(_parseStatesResponseJson, response);
    notifyListeners();
  }

  // -------------------------------
  //  FIX: Auto-reset invalid state
  // -------------------------------
  void setSelectedState(String? state) {
    // Extract list of valid states
    final validStates = _states.map((e) => e.state).toList();

    // If junk text → null
    if (state != null && !validStates.contains(state)) {
      _selectedState = null;
    } else {
      _selectedState = state;
    }

    // Reset district when state changes
    _selectedDistrict = null;

    // Clear errors
    stateError = null;
    districtError = null;

    notifyListeners();
  }

  // -----------------------------------
  //  FIX: Auto-reset invalid district
  // -----------------------------------
  void setSelectedDistrict(String? district) {
    final validDistricts = districts;

    // If junk text → null
    if (district != null && !validDistricts.contains(district)) {
      _selectedDistrict = null;
    } else {
      _selectedDistrict = district;
    }

    districtError = null;
    notifyListeners();
  }

  // Reset both state + district
  void clearState() {
    _selectedState = null;
    _selectedDistrict = null;
    notifyListeners();
  }

  // -----------------------------------
  //  Validation
  // -----------------------------------
  bool validate() {
    bool isValid = true;

    if (_selectedState == null || _selectedState!.isEmpty) {
      stateError = 'Please select a state';
      isValid = false;
    } else {
      stateError = null;
    }

    if (_selectedDistrict == null || _selectedDistrict!.isEmpty) {
      districtError = 'Please select a district';
      isValid = false;
    } else {
      districtError = null;
    }

    notifyListeners();
    return isValid;
  }

  // -----------------------------------
  //  Page title logic
  // -----------------------------------
  String? _pageTitle;
  String? get pageTitle => _pageTitle;

  void setPageTitle(String title) {
    _pageTitle = title;
    notifyListeners();
  }

  void setPageNull() {
    _pageTitle = null;
    notifyListeners();
  }
}
