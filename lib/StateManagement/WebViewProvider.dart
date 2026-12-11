import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

class WebViewProvider extends ChangeNotifier {
  late WebViewController controller;
  bool isLoading = true;

  Future<void> initPrivacyPolicyWebView(String url) async {
    final PlatformWebViewControllerCreationParams params;

    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    controller = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            isLoading = true;
            notifyListeners();
          },
          onPageFinished: (url) {
            isLoading = false;
            notifyListeners();
          },
        ),
      )
      ..loadRequest(Uri.parse(url));

    notifyListeners();
  }
}

class WebViewProviderHtml extends ChangeNotifier {
  WebViewController? controller;
  bool isLoading = true;
  String? currentUrl; // ✅ Add this

  Future<void> initPrivacyPolicyWebView(String url) async {
    final PlatformWebViewControllerCreationParams params =
        const PlatformWebViewControllerCreationParams();

    controller = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            isLoading = true;
            notifyListeners();
          },
          onPageFinished: (_) async {
            isLoading = false;
            currentUrl =
                await controller?.currentUrl(); // ✅ Capture current URL
            notifyListeners();
          },
        ),
      )
      ..loadRequest(Uri.parse(url));

    notifyListeners();
  }
}
