import 'package:flutter/foundation.dart';

class PaymentModeProvider with ChangeNotifier {

  void setSelectedModesFromString(String modeString) {
    _selectedModes.clear();

    final inputModes = modeString
        .split(',')
        .map((m) => m.trim().toLowerCase())
        .toSet();

    final allModes = [...cash, ...upi, ...online];

    for (final mode in allModes) {
      if (inputModes.contains(mode.toLowerCase())) {
        _selectedModes.add(mode);
      }
    }

    notifyListeners();
  }

  // ✅ Pre-select COD by default
  final Set<String> _selectedModes = {'COD'};

  final List<String> cash    = ['COD'];
  final List<String> upi     = ['Google Pay', 'BHIM UPI', 'Phone Pe', 'Paytm'];
  final List<String> online  = ['EMI', 'NET Banking', 'Debit Card', 'Credit Card'];

  Set<String> get selectedModes => _selectedModes;

  bool isSelected(String mode) => _selectedModes.contains(mode);

  void toggleMode(String mode) {
    if (_selectedModes.contains(mode)) {
      _selectedModes.remove(mode);
    } else {
      _selectedModes.add(mode);
    }
    notifyListeners();
  }

  void toggleGroup(List<String> group) {
    final allSelected = group.every(_selectedModes.contains);
    if (allSelected) {
      _selectedModes.removeAll(group);
    } else {
      _selectedModes.addAll(group);
    }
    notifyListeners();
  }

  /// Reset back to the default state (only COD)
  void resetToDefault() {
    _selectedModes
      ..clear()
      ..add('COD');
    notifyListeners();
  }

  bool isGroupSelected(List<String> group) =>
      group.every((item) => _selectedModes.contains(item));

  String get selectedModesString =>
      _selectedModes.map((m) => m.trim().toUpperCase()).join(',');
}
