import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:srankbazaar/CustomWidget/SrankButton.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../Constant/ConstantColor.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';

class PdfViewerScreen extends StatelessWidget {
  const PdfViewerScreen({Key? key}) : super(key: key);

  Future<String?> _downloadPdf(String url, {bool toDownloads = false}) async {
    try {
      Directory dir;
      if (Platform.isAndroid && toDownloads) {
        final status = await Permission.storage.request();
        if (!status.isGranted) return null;
        dir = Directory('/storage/emulated/0/Download');
      } else {
        dir = await getTemporaryDirectory();
      }

      final filePath = '${dir.path}/certificate.pdf';
      final response = await Dio().download(url, filePath);

      if (response.statusCode == 200) return filePath;
    } catch (_) {}
    return null;
  }

  Future<void> _downloadAndSavePdf(String url, BuildContext context) async {
    final path = await _downloadPdf(url, toDownloads: true);
    if (path != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF saved to Downloads folder')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to download PDF')),
      );
    }
  }

  Future<void> _sharePdf(String url, BuildContext context) async {
    final path = await _downloadPdf(url);
    if (path != null) {
      // ignore: deprecated_member_use
      await Share.shareXFiles([XFile(path)],
          text: 'Here is your certificate PDF.');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to prepare PDF for sharing')),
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
          title: const Text("PDF Viewer"),
          backgroundColor: CustomColor.topBars,
        ),
        body: const Padding(
          padding: EdgeInsets.only(top: 20.0, left: 16.0, right: 16.0),
          child: Text(
            "Not Found Certificate",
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
        title: const Text("PDF Viewer"),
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
                        text: "Download",
                        onPressed: () => _downloadAndSavePdf(pdfUrl, context))),
                SizedBox(
                    width: 150,
                    child: SrankButton(
                        text: "Share",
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
