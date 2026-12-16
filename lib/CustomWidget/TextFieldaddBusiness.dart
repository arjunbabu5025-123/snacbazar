import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class FromTextField extends StatefulWidget {
  final VoidCallback? onSuffixTap;
  final TextEditingController controller;
  final String hintText;
  final IconData? prefixIcon;
  final String? prefixText;
  final bool? isPassword;
  final TextInputType keyboardType;
  final int maxLines;
  final String? errorText;
  final List<TextInputFormatter>? inputFormatters;
  final void Function(String)? onChanged;
  final bool enabled;
  final List<String>? autofillHints;
  final bool autofocus;

  final FocusNode? focusNode; // ✅ NEW

  const FromTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.prefixIcon,
    this.prefixText,
    this.isPassword,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.errorText,
    this.inputFormatters,
    this.onChanged,
    this.enabled = true,
    this.autofillHints,
    this.autofocus = false,
    this.onSuffixTap,
    this.focusNode, // ✅ NEW
  });

  @override
  State<FromTextField> createState() => _FromTextFieldState();
}

class _FromTextFieldState extends State<FromTextField> {
  late FocusNode _internalFocusNode;
  bool _obscureText = true;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? _internalFocusNode;

  void _onFocusChange() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();

    _internalFocusNode = FocusNode();
    _effectiveFocusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant FromTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode).removeListener(_onFocusChange);
      _effectiveFocusNode.addListener(_onFocusChange);
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_onFocusChange);
    _internalFocusNode.dispose();
    super.dispose();
  }

  // ---------------------------------------------------
  //  Suffix Logic
  // ---------------------------------------------------
  Widget? _buildSuffixIcon() {
    if (widget.isPassword == null) return null;

    if (widget.isPassword == true) {
      return GestureDetector(
        onTap: () => setState(() => _obscureText = !_obscureText),
        child: Icon(
          _obscureText ? Icons.visibility_off : Icons.visibility,
          color: Colors.black54,
        ),
      );
    }

    if (widget.isPassword == false && widget.onSuffixTap != null) {
      return GestureDetector(
        onTap: widget.onSuffixTap,
        child: const Padding(
          padding: EdgeInsets.all(8.0),
          child: Icon(Icons.edit, color: Colors.green),
        ),
      );
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return _buildMaterialField();
    if (Platform.isIOS) return _buildCupertinoField();
    return _buildMaterialField();
  }

  // ---------------------------------------------------
  // Cupertino (iOS)
  // ---------------------------------------------------
  Widget _buildCupertinoField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CupertinoTextField(
            focusNode: _effectiveFocusNode,
            autofocus: widget.autofocus,
            controller: widget.controller,
            placeholder: widget.hintText,
            enabled: widget.enabled,
            keyboardType: widget.keyboardType,
            maxLines: widget.isPassword == true ? 1 : widget.maxLines,
            obscureText: widget.isPassword == true ? _obscureText : false,
            inputFormatters: widget.inputFormatters,
            onChanged: widget.onChanged,
            autofillHints: widget.autofillHints,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            prefix: widget.prefixText != null
                ? Padding(
              padding: const EdgeInsets.only(left: 12, right: 4),
              child: Text(
                widget.prefixText!,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                  color: CupertinoColors.systemRed,
                ),
              ),
            )
                : widget.prefixIcon != null
                ? Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Icon(
                widget.prefixIcon,
                color: CupertinoColors.systemGrey,
              ),
            )
                : null,
            suffix: _buildSuffixIcon(),
            decoration: BoxDecoration(
              color: CupertinoColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: CupertinoColors.separator,
                width: 1.1,
              ),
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

  // ---------------------------------------------------
  // Material (Android / Web)
  // ---------------------------------------------------
  Widget _buildMaterialField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 5),
      child: TextFormField(
        focusNode: _effectiveFocusNode,
        autofocus: widget.autofocus,
        controller: widget.controller,
        obscureText: widget.isPassword == true ? _obscureText : false,
        keyboardType: widget.keyboardType,
        maxLines: widget.isPassword == true ? 1 : widget.maxLines,
        inputFormatters: widget.inputFormatters,
        onChanged: widget.onChanged,
        autofillHints: widget.autofillHints,
        enabled: widget.enabled,
        decoration: InputDecoration(
          prefixIcon: widget.prefixText != null
              ? Padding(
            padding: const EdgeInsets.only(left: 14, right: 6),
            child: Text(
              widget.prefixText!,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w600,
                color: Colors.redAccent,
              ),
            ),
          )
              : widget.prefixIcon != null
              ? Icon(widget.prefixIcon, color: Colors.black, size: 22)
              : null,
          hintText: widget.hintText,
          filled: true,
          fillColor: Colors.grey.shade50,
          suffixIcon: _buildSuffixIcon(),
          errorText: widget.errorText,
          contentPadding:
          const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade400),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
            const BorderSide(color: Colors.blue, width: 1.8),
          ),
        ),
      ),
    );
  }
}