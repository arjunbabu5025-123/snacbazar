import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:srankbazaar/Comptech.dart';

import '../../Constant/url_endpint.dart';

class BusinessConsultationScreen extends StatefulWidget {
  const BusinessConsultationScreen({super.key});

  @override
  State<BusinessConsultationScreen> createState() =>
      _BusinessConsultationScreenState();
}

class _BusinessConsultationScreenState
    extends State<BusinessConsultationScreen> {
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final emailController = TextEditingController();
  final cityController = TextEditingController();
  final businessTypeController = TextEditingController();
  final serviceTypeController = TextEditingController();
  final messageController = TextEditingController();

  final List<String> businessTypes = [
    "B2B",
    "B2C",
    "Service Provider",
    "Startup",
    "SSI",
    "MSMEs",
    "Others"
  ];

  final List<String> serviceTypes = [
    "Company Registration & Consultancy",
    "Startup & MSME Recognition",
    "GST & Compliance Support",
    "Digital Marketing & Promotion",
    "Business Growth Strategy"
  ];

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    cityController.dispose();
    businessTypeController.dispose();
    serviceTypeController.dispose();
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F5F5),
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Business Consultation",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const Text(
                    "Business Consultation",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff1E293B),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Fill out the form below and our team will connect with you to help with your business needs.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: Color(0xff64748B),
                    ),
                  ),
                  const SizedBox(height: 28),
                  _label("Full Name *"),
                  _field(
                    controller: nameController,
                    hint: "Enter full name",
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Please enter your name";
                      }
                      return null;
                    },
                  ),
                  _label("Mobile Number *"),
                  _field(
                    controller: mobileController,
                    hint: "Enter mobile number",
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please enter mobile number";
                      }
                      if (value.length != 10) {
                        return "Enter valid mobile number";
                      }
                      return null;
                    },
                  ),
                  _label("Email Address *"),
                  _field(
                    controller: emailController,
                    hint: "Enter email address",
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Please enter email address";
                      }
                      if (!RegExp(
                            r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                          ).hasMatch(value)) {
                        return "Enter valid email";
                      }
                      return null;
                    },
                  ),
                  _label("City *"),
                  _field(
                    controller: cityController,
                    hint: "Enter city",
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Please enter city";
                      }
                      return null;
                    },
                  ),
                  _label("Service Type *"),
                  _dropdownField(
                    controller: serviceTypeController,
                    hint: "Select service type",
                    items: serviceTypes,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please select service type";
                      }
                      return null;
                    },
                  ),
                  _label("Business Type *"),
                  _dropdownField(
                    controller: businessTypeController,
                    hint: "Select business type",
                    items: businessTypes,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please select business type";
                      }
                      return null;
                    },
                  ),
                  _label("Message"),
                  _field(
                    controller: messageController,
                    hint: "Write your message",
                    maxLines: 5,
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () async {
                              if (_formKey.currentState!.validate()) {
                                await submitApplication();
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff11B5E4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              "Submit Application",
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> submitApplication() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await SrankBazaar.applyConsultation(
        name: nameController.text.trim(),
        mobile: mobileController.text.trim(),
        email: emailController.text.trim(),
        city: cityController.text.trim(),
        serviceType: serviceTypeController.text,
        businessType: businessTypeController.text,
        message: messageController.text.trim(),
      );

      setState(() {
        isLoading = false;
      });

      if (response == null) {
        throw Exception("No response from server");
      }

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["status"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["message"]),
            backgroundColor: Colors.green,
          ),
        );

        _formKey.currentState!.reset();

        nameController.clear();
        mobileController.clear();
        emailController.clear();
        cityController.clear();
        serviceTypeController.clear();
        businessTypeController.clear();
        messageController.clear();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["message"] ?? "Something went wrong"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xff374151),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: Colors.grey.shade300,
          ),
        ),
      ),
    );
  }

  Widget _dropdownField({
    required TextEditingController controller,
    required String hint,
    required List<String> items,
    String? Function(String?)? validator,
  }) {
    return DropdownButtonFormField<String>(
      value: controller.text.isEmpty ? null : controller.text,
      items: items.map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value),
        );
      }).toList(),
      onChanged: (newValue) {
        setState(() {
          controller.text = newValue!;
        });
      },
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: Colors.grey.shade300,
          ),
        ),
      ),
    );
  }
}
