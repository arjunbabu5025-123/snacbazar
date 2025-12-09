import 'package:flutter/cupertino.dart';
class CustomProvider extends ChangeNotifier {
  bool _data = false;

  bool get data => _data;

  void changer() {
    _data = !_data;
    notifyListeners();
  }

  bool _showDate = false;

  bool get showDate => _showDate;

  void showDateFun() {
    _showDate = !_showDate;
    notifyListeners();
  }
  bool _showPaymetMode = false;

  bool get showPaymetMode => _showPaymetMode;

  void showPaymetModeFun() {
    _showPaymetMode = !_showPaymetMode;
    notifyListeners();
  }


  void resetAll() {
    _data = false;
    _showDate = false;
    _showPaymetMode = false;
    notifyListeners();
  }

}

class CarouselProvider with ChangeNotifier {
  int _currentTopIndex = 0;

  int get currentTopIndex => _currentTopIndex;

  void updateTopIndex(int index) {
    _currentTopIndex = index;
    notifyListeners();
  }

  int _currentMiddleIndex = 0;

  int get currentMiddleIndex => _currentMiddleIndex;

  void updateMiddleIndex(int index) {
    _currentMiddleIndex = index;
    notifyListeners();
  }

  int _currentBottomIndex = 0;

  int get currentBottomIndex => _currentBottomIndex;

  void updateBottomIndex(int index) {
    _currentBottomIndex = index;
    notifyListeners();
  }

  int _currentSubIndex = 0;

  int get currentSubIndex => _currentSubIndex;

  void updateSubIndex(int index) {
    _currentSubIndex = index;
    notifyListeners();
  }

  int _currentBusinessIndex = 0;

  int get currentBusinessIndex => _currentBusinessIndex;

  void updateBusinessIndex(int index) {
    _currentBusinessIndex = index;
    notifyListeners();
  }

  int _currentServicesIndex = 0;

  int get currentServicesIndex => _currentServicesIndex;

  void updateServicesIndex(int index) {
    _currentServicesIndex = index;
    notifyListeners();
  }


}


