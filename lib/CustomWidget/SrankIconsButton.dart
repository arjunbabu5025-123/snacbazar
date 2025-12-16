import 'package:flutter/material.dart';

class SrankIcon extends StatelessWidget {
  final int textlength;
  final IconData icon; // Icon parameter
  final Color color; // Color parameter
  final String text; // Text parameter (for tooltip or display)
  final VoidCallback? onPressed; // Optional callback for onPressed
  final double iconSize; // Icon size parameter
  final double textSize; // Icon size parameter

  const SrankIcon({
    Key? key,
    this.icon = Icons.location_on, // Default to location icon
    this.color = Colors.green, // Default to green color
    this.text = '', // Default to empty string for text
    this.onPressed, // Optional onPressed
    this.iconSize = 24.0,
    this.textSize = 12,
    this.textlength = 7, // Default icon size
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: text.isNotEmpty
          ? Row(
              children: [
                Icon(icon,
                    color: color,
                    size:
                        iconSize), // Use the icon passed or default, with size
                Text(
                  text.length > textlength
                      ? text.substring(0, textlength) + '...'
                      : text,
                  style: TextStyle(
                    fontSize: textSize,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            )
          : Icon(icon,
              color: color,
              size: iconSize), // Just the icon if no text, with size
      onPressed:
          onPressed, // Use the provided onPressed or null if not provided
    );
  }
}
