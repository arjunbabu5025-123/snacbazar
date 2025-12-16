import 'package:flutter/foundation.dart';
import 'package:srankbazaar/Comptech.dart';

class HrmsBottomNavBarProvider with ChangeNotifier {
  int _selectedIndex = 0;

  int get selectedIndex => _selectedIndex;

  void setIndex(int index) {
    HapticFeedback.lightImpact();
    _selectedIndex = index;
    notifyListeners(); // Notifies widgets listening to this provider
  }
}
