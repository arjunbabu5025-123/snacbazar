import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../CustomWidget/TextFieldaddBusiness.dart';

class ReportProblemPage extends StatefulWidget {
  const ReportProblemPage({super.key});

  @override
  State<ReportProblemPage> createState() => _ReportProblemPageState();
}

class _ReportProblemPageState extends State<ReportProblemPage> {
  final TextEditingController _problemController = TextEditingController();
  String? errorText;

  @override
  void dispose() {
    _problemController.dispose();
    super.dispose();
  }

  void _submitReport() {
    final text = _problemController.text.trim();

    if (text.isEmpty) {
      setState(() {
        errorText = "describe_problem".tr;
      });
      return;
    }

    setState(() {
      errorText = null;
    });

    // ✅ यहाँ रिपोर्ट भेजने का लॉजिक डालें
    print("Report submitted: $text");

    // Alert दिखाएँ
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("report_sent".tr),
        content: Text("thank_you_report_received".tr),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Get.back(); // वापस जाएँ
            },
            child: Text("ok".tr),
          ),
        ],
      ),
    );

    // रिपोर्ट भेजने के बाद text clear करें
    _problemController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("report_a_problem".tr),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "describe_issue".tr,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 12),
              FromTextField(
                maxLines: 6,
                errorText: errorText,
                controller: _problemController,
                hintText: "write_problem_here".tr,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.send),
                  label: Text("submit_report".tr),
                  onPressed: _submitReport,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "feedback_message".tr,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
