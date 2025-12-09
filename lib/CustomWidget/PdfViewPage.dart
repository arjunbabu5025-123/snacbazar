
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PdfViewPage extends StatelessWidget {
  final String Name;
  final String pdfUrl;

  const PdfViewPage({required this.pdfUrl, super.key, required this.Name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title:  Text(Name)),
      body: SfPdfViewer.network(pdfUrl),
    );
  }
}
