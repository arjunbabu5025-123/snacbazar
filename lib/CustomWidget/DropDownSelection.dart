import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

class CustomDropdown extends StatelessWidget {
  final String? value;
  final List<String> options;
  final Function(String?) onChanged;
  final String placeholder;

  const CustomDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.placeholder = "Select Option",
  });

  @override
  Widget build(BuildContext context) {
    if (Platform.isIOS) {
      // ✅ Cupertino Style
      return GestureDetector(
        onTap: () {
          showCupertinoModalPopup(
            context: context,
            builder: (_) => Container(
              height: 250,
              color: Colors.white,
              child: Column(
                children: [
                  Expanded(
                    child: CupertinoPicker(
                      backgroundColor: Colors.white,
                      itemExtent: 32,
                      scrollController: FixedExtentScrollController(
                        initialItem:
                            value != null ? options.indexOf(value!) : 0,
                      ),
                      onSelectedItemChanged: (index) {
                        onChanged(options[index]);
                      },
                      children:
                          options.map((e) => Center(child: Text(e))).toList(),
                    ),
                  ),
                  CupertinoButton(
                    child:  Text("done".tr),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value ?? placeholder,
                style: TextStyle(
                  color: value == null ? Colors.grey : Colors.black,
                ),
              ),
              const Icon(CupertinoIcons.chevron_down),
            ],
          ),
        ),
      );
    } else {
      // ✅ Android Material Dropdown
      return DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.blue[50],
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        items: options.map((String val) {
          return DropdownMenuItem<String>(
            value: val,
            child: Text(val),
          );
        }).toList(),
        onChanged: onChanged,
      );
    }
  }
}
