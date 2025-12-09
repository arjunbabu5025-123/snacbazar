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
        errorText = "Please describe the problem.";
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
        title: const Text("Report Sent"),
        content: const Text("Thank you! We have received your problem."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Get.back(); // वापस जाएँ
            },
            child: const Text("OK"),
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
        title: const Text("Report a Problem"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Please describe the issue you're facing:",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 12),
              FromTextField(
                maxLines: 6,
                errorText: errorText,
                controller: _problemController,
                hintText: "Write your problem here...",
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.send),
                  label: const Text("Submit Report"),
                  onPressed: _submitReport,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "We value your feedback. Our team will review the issue and get back to you as soon as possible.",
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
