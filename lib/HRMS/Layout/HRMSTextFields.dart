// import 'package:flutter/material.dart';
//
// class FromTextField extends StatefulWidget {
//   final TextEditingController controller;
//   final String hintText;
//   final IconData? prefixIcon;
//   final bool isPassword;
//   final TextInputType keyboardType;
//   final int maxLines;
//   final String? errorText; // ✅ Error text support
//
//   const FromTextField({
//     Key? key,
//     required this.controller,
//     required this.hintText,
//     this.prefixIcon,
//     this.isPassword = false,
//     this.keyboardType = TextInputType.text,
//     this.maxLines = 1,
//     this.errorText,
//   }) : super(key: key);
//
//   @override
//   State<FromTextField> createState() => _FromTextFieldState();
// }
//
// class _FromTextFieldState extends State<FromTextField> {
//   final FocusNode _focusNode = FocusNode();
//
//   @override
//   void initState() {
//     super.initState();
//     _focusNode.addListener(() {
//       setState(() {}); // Rebuild UI when focus changes
//     });
//   }
//
//   @override
//   void dispose() {
//     _focusNode.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isFocused = _focusNode.hasFocus;
//     final fillColor = isFocused ? Colors.green.shade100 : Colors.green.shade50;
//
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: TextFormField(
//         controller: widget.controller,
//         obscureText: widget.isPassword,
//         keyboardType: widget.keyboardType,
//         maxLines: widget.maxLines,
//         focusNode: _focusNode,
//         style: const TextStyle(fontSize: 16),
//         decoration: InputDecoration(
//           prefixIcon: widget.prefixIcon != null
//               ? Icon(widget.prefixIcon, color: Colors.black)
//               : null,
//           hintText: widget.hintText,
//           hintStyle: const TextStyle(color: Colors.grey),
//           filled: true,
//           fillColor: fillColor,
//           errorText: widget.errorText, // ✅ Correct way for validation display
//           contentPadding: const EdgeInsets.symmetric(
//               vertical: 16.0, horizontal: 16.0),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12.0),
//             borderSide: BorderSide.none,
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// import 'package:flutter/material.dart';
//
// class FromTextField extends StatefulWidget {
//   final TextEditingController controller;
//   final String hintText;
//   final IconData? prefixIcon;
//   final bool isPassword;
//   final TextInputType keyboardType;
//   final int maxLines;
//   final String? errorText; // ✅ Error text support
//
//   const FromTextField({
//     Key? key,
//     required this.controller,
//     required this.hintText,
//     this.prefixIcon,
//     this.isPassword = false,
//     this.keyboardType = TextInputType.text,
//     this.maxLines = 1,
//     this.errorText,
//   }) : super(key: key);
//
//   @override
//   State<FromTextField> createState() => _FromTextFieldState();
// }
//
// class _FromTextFieldState extends State<FromTextField> {
//   final FocusNode _focusNode = FocusNode();
//
//   @override
//   void initState() {
//     super.initState();
//     _focusNode.addListener(() {
//       setState(() {}); // Rebuild UI when focus changes
//     });
//   }
//
//   @override
//   void dispose() {
//     _focusNode.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isFocused = _focusNode.hasFocus;
//     final fillColor = isFocused ? Colors.green.shade100 : Colors.green.shade50;
//
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: TextFormField(
//         controller: widget.controller,
//         obscureText: widget.isPassword,
//         keyboardType: widget.keyboardType,
//         maxLines: widget.maxLines,
//         focusNode: _focusNode,
//         style: const TextStyle(fontSize: 16),
//         decoration: InputDecoration(
//           prefixIcon: widget.prefixIcon != null
//               ? Icon(widget.prefixIcon, color: Colors.black)
//               : null,
//           hintText: widget.hintText,
//           hintStyle: const TextStyle(color: Colors.grey),
//           filled: true,
//           fillColor: fillColor,
//           errorText: widget.errorText, // ✅ Correct way for validation display
//           contentPadding: const EdgeInsets.symmetric(
//               vertical: 16.0, horizontal: 16.0),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12.0),
//             borderSide: BorderSide.none,
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

import '../../Constant/AppFonts.dart'; // kIsWeb के लिए

class Hrmstextfields extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData? prefixIcon;
  final bool isPassword;
  final TextInputType keyboardType;
  final int maxLines;
  final String? errorText;
  final List<TextInputFormatter>? inputFormatters;
  final void Function(String)? onChanged;
  final bool enabled;
  final List<String>? autofillHints; // ✅ Added Autofill support
  final bool autofocus;
  const Hrmstextfields({
    Key? key,
    required this.controller,
    required this.hintText,
    this.prefixIcon,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.errorText,
    this.inputFormatters,
    this.onChanged,
    this.enabled = true,
    this.autofillHints,
    this.autofocus = false,
  }) : super(key: key);

  @override
  State<Hrmstextfields> createState() => _FromTextFieldState();
}

class _FromTextFieldState extends State<Hrmstextfields> {
  final FocusNode _focusNode = FocusNode();
  bool _obscureText = true;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isFocused = _focusNode.hasFocus;
    final fillColor = isFocused ? Colors.blue.shade100 : Colors.white;

    // ✅ Web → Material TextField
    if (kIsWeb) return _buildMaterialField(fillColor);

    // ✅ iOS → Cupertino TextField
    if (Platform.isIOS) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CupertinoTextField(
              autofocus: widget.autofocus,
              controller: widget.controller,
              placeholder: widget.hintText,
              enabled: widget.enabled,
              keyboardType: widget.keyboardType,
              maxLines: widget.isPassword ? 1 : widget.maxLines,
              obscureText: widget.isPassword ? _obscureText : false,
              inputFormatters: widget.inputFormatters,
              onChanged: widget.onChanged,
              autofillHints: widget.autofillHints, // ✅ iOS AutoFill
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              prefix: widget.prefixIcon != null
                  ? Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Icon(widget.prefixIcon,
                          color: CupertinoColors.secondaryLabel),
                    )
                  : null,
              suffix: widget.isPassword
                  ? GestureDetector(
                      onTap: () => setState(() => _obscureText = !_obscureText),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Icon(
                          _obscureText
                              ? CupertinoIcons.eye_slash
                              : CupertinoIcons.eye,
                          color: CupertinoColors.systemGrey,
                        ),
                      ),
                    )
                  : null,
              decoration: BoxDecoration(
                color: CupertinoColors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: CupertinoColors.separator),
              ),
            ),
            if (widget.errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 4),
                child: Text(
                  widget.errorText!,
                  style: const TextStyle(
                    color: CupertinoColors.systemRed,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    // ✅ Android → Material TextField
    return _buildMaterialField(fillColor);
  }

  Widget _buildMaterialField(Color fillColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 5),
      child: TextFormField(
        autofocus: widget.autofocus,
        controller: widget.controller,
        obscureText: widget.isPassword,
        keyboardType: widget.keyboardType,
        maxLines: widget.maxLines,
        focusNode: _focusNode,
        inputFormatters: widget.inputFormatters,
        onChanged: widget.onChanged,
        autofillHints: widget.autofillHints,
        style: AppFonts.poppins(size: 18),
        enabled: widget.enabled,
        decoration: InputDecoration(
          prefixIcon: widget.prefixIcon != null
              ? Icon(widget.prefixIcon, color: Colors.black, size: 20)
              : null,
          prefixIconConstraints:
              const BoxConstraints(minWidth: 40, minHeight: 20),
          hintText: widget.hintText,
          hintStyle: AppFonts.firaSans(size: 15, weight: FontWeight.w300),
          filled: true,
          fillColor: Colors.white,
          errorText:
              (widget.errorText != null && widget.errorText!.trim().isNotEmpty)
                  ? widget.errorText
                  : null,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 10.0,
            horizontal: 12.0,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(
              color: CupertinoColors.systemGrey, // default border
              width: 1.0,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(
              color: CupertinoColors.systemGrey, // enabled (not focused) border
              width: 1.0,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(
              color: fillColor, // focused border stays grey
              width: 1.5,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: const BorderSide(
              color: CupertinoColors.systemGrey, // error border
              width: 1.5,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(
              color: Colors.blue.shade600,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
