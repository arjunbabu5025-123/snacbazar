import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../CustomWidget/ProgressBarCustom.dart';
import '../StateManagement/WebViewProvider.dart';

class Webviewshow extends StatefulWidget {
  const Webviewshow({Key? key}) : super(key: key);

  @override
  State<Webviewshow> createState() => _WebviewshowState();
}

class _WebviewshowState extends State<Webviewshow> {
  late WebViewProviderHtml provider;

  @override
  void initState() {
    super.initState();
    final Map arguments = Get.arguments ?? {};
    provider = Provider.of<WebViewProviderHtml>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.initPrivacyPolicyWebView('${arguments['/url']}');
    });
  }

  @override
  Widget build(BuildContext context) {
    provider = Provider.of<WebViewProviderHtml>(context);

    return WillPopScope(
      onWillPop: () async {
        if (provider.controller != null &&
            await provider.controller!.canGoBack()) {
          provider.controller!.goBack();
          return false;
        }
        return true;
      },
      child: CupertinoPageScaffold(
        navigationBar: CupertinoNavigationBar(
          middle: Text(Uri.tryParse(provider.currentUrl ?? '')?.host ?? ''),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: provider.controller == null
                    ?  Center(child: PlatformProgress())
                    : Stack(
                        children: [
                          WebViewWidget(controller: provider.controller!),
                          if (provider.isLoading)
                            const Center(child: CupertinoActivityIndicator()),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
