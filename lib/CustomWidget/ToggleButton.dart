import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SrankToggle extends StatefulWidget {
  final Color backColor;
  final String text;
  final bool initialValue;
  final ValueChanged<bool> onChanged;

  const SrankToggle({
    super.key,
    required this.text,
    required this.onChanged,
    this.initialValue = false,
    this.backColor = Colors.green,
  });

  @override
  State<SrankToggle> createState() => _SrankToggleState();
}

class _SrankToggleState extends State<SrankToggle> {
  late bool isSwitched;

  @override
  void initState() {
    super.initState();
    isSwitched = widget.initialValue;
  }

  void _handleToggle(bool value) {
    setState(() {
      isSwitched = value;
    });
    widget.onChanged(value); // return ON/OFF to parent
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.text, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 10),
        Platform.isIOS
            ? CupertinoSwitch(
                value: isSwitched,
                activeTrackColor: widget.backColor,
                onChanged: _handleToggle,
              )
            : Switch(
                value: isSwitched,
                activeThumbColor: widget.backColor,
                onChanged: _handleToggle,
              ),
      ],
    );
  }
}
