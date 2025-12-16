import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../CustomFunction.dart';

class SrankFormFiledEmail extends StatelessWidget {
  final TextEditingController
      textEditingController; // Required text editing controller
  final String? labelText; // Label text for the input field
  final Icon icon; // Icon for the input field
  final TextInputType keyboardType; // Keyboard type for the input field
  final FocusNode? focusNode; // Focus node for managing focus state

  const SrankFormFiledEmail({
    Key? key,
    this.labelText, // Default label text
    this.icon = const Icon(Icons.email, size: 24.0), // Default icon with size
    required this.textEditingController, // Required text editing controller
    this.keyboardType = TextInputType.text, // Default keyboard type
    this.focusNode, // Optional focus node
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FadeInRight(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 5, 20, 5),
        child: TextFormField(
          controller: textEditingController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(width: 1, color: Colors.green),
              ),
              labelText: labelText,
              prefixIcon: icon,
              prefixIconColor: Colors.green),
          style: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.normal, color: Colors.black),
          validator: (input) {
            if (input!.isEmpty) {
              return "fieldNotEmpty".tr;
            } else if (!isValidEmail(textEditingController.text)) {
              return "validEmail".tr;
            }
            return null;
          },
        ),
      ),
    );
  }
}

class SrankFormTextFiled extends StatelessWidget {
  final TextEditingController
      textEditingController; // Required text editing controller
  final String? labelText; // Label text for the input field
  final Icon icon; // Icon for the input field
  final TextInputType keyboardType; // Keyboard type for the input field
  final FocusNode? focusNode; // Focus node for managing focus state
  final bool valid; // Focus node for managing focus state

  const SrankFormTextFiled({
    Key? key,
    this.labelText, // Default label text
    this.icon = const Icon(Icons.email, size: 24.0), // Default icon with size
    required this.textEditingController, // Required text editing controller
    this.keyboardType = TextInputType.text, // Default keyboard type
    this.focusNode, // Optional focus node
    this.valid = false, // Optional focus node
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FadeInRight(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 5, 20, 5),
        child: TextFormField(
          controller: textEditingController,
          keyboardType: keyboardType,
          decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(width: 1, color: Colors.green),
              ),
              labelText: labelText,
              prefixIcon: icon,
              prefixIconColor: Colors.green),
          style: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.normal, color: Colors.black),
          validator: (input) {
            if (valid) {
              return null;
            }
            if (input!.isEmpty) {
              return "fieldNotEmpty".tr;
            }
            return null;
          },
        ),
      ),
    );
  }
}
