import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:srankbazaar/CustomFunction.dart';
import 'package:srankbazaar/CustomWidget/SrankButton.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:srankbazaar/Constant/ConstantColor.dart';
import '../service/api_client.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';

class PdfViewerScreen extends StatelessWidget {
  const PdfViewerScreen({super.key});

  Future<String?> _downloadPdf(String url, {bool toDownloads = false}) async {
    try {
      Directory dir;
      if (Platform.isAndroid && toDownloads) {
        bool isGranted = await requestStoragePermission();
        if (!isGranted) return null;
        dir = Directory('/storage/emulated/0/Download');
      } else {
        dir = await getTemporaryDirectory();
      }

      final filePath = '${dir.path}/certificate.pdf';
      final response =
          await ApiClient.instance.downloadDio.download(url, filePath);

      if (response.statusCode == 200) return filePath;
    } catch (_) {}
    return null;
  }

  Future<void> _downloadAndSavePdf(String url, BuildContext context) async {
    final path = await _downloadPdf(url, toDownloads: true);
    if (!context.mounted) return;
    if (path != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('pdf_saved_downloads'.tr)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('failed_download_pdf'.tr)),
      );
    }
  }

  Future<void> _sharePdf(String url, BuildContext context) async {
    final path = await _downloadPdf(url);
    if (path != null) {
      // ignore: deprecated_member_use
      await Share.shareXFiles([XFile(path)],
          text: 'certificate_pdf_message'.tr);
    } else {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('failed_prepare_pdf_sharing'.tr)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> arguments = Get.arguments ?? {};
    final String? businessId = arguments['/businessId'];

    if (businessId == null || businessId.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text("pdf_viewer".tr),
          backgroundColor: CustomColor.topBars,
        ),
        body: Padding(
          padding: EdgeInsets.only(top: 20.0, left: 16.0, right: 16.0),
          child: Text(
            "not_found_certificate".tr,
            style: TextStyle(color: Colors.red, fontSize: 16),
          ),
        ),
      );
    }

    final String pdfUrl =
        'https://srankbazaar.com/API/finalcertificate.php?businessId=$businessId';

    return Scaffold(
      backgroundColor: CustomColor.backgroundBar,
      appBar: AppBar(
        title: Text("pdf_viewer".tr),
        backgroundColor: CustomColor.topBars,
      ),
      body: Column(
        children: [
          Expanded(child: SfPdfViewer.network(pdfUrl)),
          Padding(
            padding:
                const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                SizedBox(
                    width: 150,
                    child: SrankButton(
                        text: "download".tr,
                        onPressed: () => _downloadAndSavePdf(pdfUrl, context))),
                SizedBox(
                    width: 150,
                    child: SrankButton(
                        text: "share".tr,
                        onPressed: () => _sharePdf(pdfUrl, context))),
              ],
            ),
          ),
          SizedBox(
            height: 30,
          )
        ],
      ),
    );
  }
}
