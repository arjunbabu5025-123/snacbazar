import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Route/RoutesNames.dart';
import '../UserRepository.dart';

class RegistrationMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final isAuthenticated = _checkIfUserLoggedIn();

    if (isAuthenticated) {
      return RouteSettings(
        name: Routes.home,
      );
    }

    if (route != null) {
      final uri = Uri.parse(route);
      final referCode = uri.queryParameters['refer_code'];
      if (uri.path == "/registration" &&
          referCode != null &&
          referCode.isNotEmpty) {
        return RouteSettings(
          name: uri.path,
          arguments: {'refer_code': referCode},
        );
      }
    }

    return null; // कोई redirect मत करो
  }

  bool _checkIfUserLoggedIn() {
    final suid = UserRepository.getSUID(); // SharedPreferences check
    return suid != null && suid.isNotEmpty;
  }
}
