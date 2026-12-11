import 'package:flutter/cupertino.dart';
import '../Database/DBHelper.dart';
import '../Model/Dynamic/Category.dart';

class RecomendedServices extends ChangeNotifier {
  List<Category> _recomendedServices = [];
  List<Category> get recomendedServices => _recomendedServices;

  Future<void> RecomendedListCheck(Category category) async {
    final db = DBHelper.getInstance;
    bool categoryExists =
        _recomendedServices.any((item) => item.id == category.id);
    if (categoryExists) {
      await db.updateCreatedAt(category.id);
    } else {
      if (_recomendedServices.length >= 8) {
        await db.deleteOldestCategory();
      }
      await db.addCategory(category);
    }
    RecomenededUpdate();
    notifyListeners();
  }

  Future<void> RecomenededUpdate() async {
    _recomendedServices = await DBHelper.getInstance.getCategoryList();
  }
}
