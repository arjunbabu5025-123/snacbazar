// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// import '../UserRepository.dart';
//
// class RegistrationMiddleware extends GetMiddleware {
//   @override
//   RouteSettings? redirect(String? route) {
//     final isAuthenticated = _checkIfUserLoggedIn();
//
//     if (isAuthenticated) {
//       return RouteSettings(
//         name: '/home',
//       );
//     }
//
//     if (route != null) {
//       final uri = Uri.parse(route);
//       final referCode = uri.queryParameters['refer_code'];
//
//       if (uri.path == "/registration" && referCode != null && referCode.isNotEmpty) {
//         return RouteSettings(
//           name: uri.path,
//           arguments: {'refer_code': referCode},
//         );
//       }
//     }
//
//     return null; // कोई redirect मत करो
//   }
//
//   bool _checkIfUserLoggedIn() {
//     final suid = UserRepository.getSUID(); // SharedPreferences check
//     return suid != null && suid.isNotEmpty;
//   }
// }



class Test
{

  static void test1(){


    Set<int> set = <int>{};
    set.add(1);
    set.add(2);
    set.add(3);
    set.add(4);
    set.add(5);
    set.add(6);
    set.add(6);


    Set<int> set1 = <int>{};
    set1.add(1);
    set1.add(2);
    set1.add(3);
    set1.add(4);
    set1.add(5);
    set1.add(7);
    set1.add(8);


    print(set.union(set1));
    print(set.intersection(set1));
    print(set.difference(set1));
    print(set.contains(2));




  }


}