import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'
    show
        BuildContext,
        Color,
        Colors,
        FontStyle,
        FontWeight,
        StatefulWidget,
        Text,
        TextAlign,
        TextStyle,
        TextDecoration,
        VoidCallback,
        Widget,
        GestureDetector,
        TextOverflow,
        Row,
        CrossAxisAlignment,
        Flexible;
import 'package:get/get_utils/src/extensions/internacionalization.dart';

import '../Constant/ConstantColor.dart';

enum SranKTextType { heading, about }

class SranKText extends StatefulWidget {
  final int textlength;
  final TextAlign textAlign;
  final String TxtName;
  final double? Txtsize;
  final Color? TxtColor;
  final String? TxtFamily;
  final VoidCallback? Txtcallback;
  final FontWeight? Txtfontweight;
  final FontStyle? TxtfontStyle;
  final TextStyle? textStyle;
  final SranKTextType type;
  final int maxLines;
  final TextOverflow? overflow;

  const SranKText({
    super.key,
    required this.TxtName,
    this.Txtsize,
    this.TxtColor,
    this.TxtFamily,
    this.Txtcallback,
    this.Txtfontweight,
    this.TxtfontStyle,
    this.textAlign = TextAlign.start,
    this.type = SranKTextType.heading,
    this.textlength = 37,
    this.maxLines = 2,
    this.textStyle,
    this.overflow,
  });

  @override
  State<SranKText> createState() => _SranKTextState();
}

class _SranKTextState extends State<SranKText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final isIOS = Platform.isIOS;

    final TextStyle style = widget.textStyle ??
        TextStyle(
          fontFamily: widget.TxtFamily ?? (isIOS ? 'SanFrancisco' : 'Roboto'),
          fontSize: widget.Txtsize ??
              (widget.type == SranKTextType.heading ? 22 : 15),
          fontWeight: widget.Txtfontweight ??
              (widget.type == SranKTextType.heading
                  ? FontWeight.bold
                  : FontWeight.normal),
          fontStyle: widget.TxtfontStyle ?? FontStyle.normal,
          color: widget.TxtColor ??
              (widget.type == SranKTextType.heading
                  ? (isIOS ? CupertinoColors.label : Colors.black)
                  : (isIOS ? CupertinoColors.systemGrey : Colors.grey[600]!)),
          decoration: TextDecoration.none,
        );

    final bool showToggle = widget.TxtName.length > widget.textlength;

    if (!showToggle) {
      return Text(
        widget.TxtName,
        textAlign: widget.textAlign,
        maxLines: widget.maxLines,
        overflow: widget.overflow ?? TextOverflow.ellipsis,
        softWrap: true,
        style: style,
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: Text(
            widget.TxtName,
            textAlign: widget.textAlign,
            maxLines: _expanded ? null : widget.maxLines,
            overflow: _expanded
                ? TextOverflow.visible
                : (widget.overflow ?? TextOverflow.ellipsis),
            softWrap: true,
            style: style,
          ),
        ),
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.only(left: 4.0),
            child: Text(
              _expanded ? 'viewLess'.tr : 'viewMore'.tr,
              style: style.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color[400],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
