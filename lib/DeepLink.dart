import 'package:app_links/app_links.dart';
import 'package:get/get.dart';

import 'UserRepository.dart';

class DeepLinkService {
  final _appLinks = AppLinks();

  Future<void> initDeepLinks() async {
    final initialUri = await _appLinks.getInitialLink();
    if (initialUri != null) {
      _handleUri(initialUri);
    }
    _appLinks.uriLinkStream.listen((uri) {
      _handleUri(uri);
    });
  }

  Future<void> _handleUri(Uri uri) async {
    if (uri.path == "/registration") {
      final referCode = uri.queryParameters["refer_code"];

      bool isAuthenticated = await _checkIfUserLoggedIn();

      if (isAuthenticated) {
        Get.offAllNamed("/home");
      } else {
        Get.toNamed("/registration", arguments: {"refer_code": referCode});
      }
    }
  }

  Future<bool> _checkIfUserLoggedIn() async {
    final suid = UserRepository.getSUID();
    return suid != null && suid.isNotEmpty;
  }
}
