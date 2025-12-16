import 'package:flutter/material.dart';

import 'dart:io' show Platform;
import 'package:flutter/cupertino.dart';

void showConfirmationDialog({
  required BuildContext context,
  required String title,
  required String message,
  String? confirmButtonText,
  String? cancelButtonText,
  VoidCallback? onConfirm,
  VoidCallback? onCancel,
}) {
  if (Platform.isIOS) {
    // 👇 iOS Style Dialog
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(message),
        ),
        actions: [
          if (onCancel != null ||
              cancelButtonText != null) // ✅ Cancel tab hi dikhega
            CupertinoDialogAction(
              onPressed: onCancel ?? () => Navigator.of(context).pop(),
              isDestructiveAction: true,
              child: Text(cancelButtonText ?? "Cancel"),
            ),
          CupertinoDialogAction(
            onPressed:
                onConfirm ?? () => Navigator.of(context).pop(), // ✅ default pop
            isDefaultAction: true,
            child: Text(confirmButtonText ?? "OK"), // ✅ default OK
          ),
        ],
      ),
    );
  } else {
    // 👇 Android Material Style Dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 10,
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(fontSize: 16, color: Colors.black87),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        actions: [
          Row(
            children: [
              if (onCancel != null ||
                  cancelButtonText != null) // ✅ Cancel tab hi dikhega
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onCancel ?? () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent.shade200,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    label: Text(
                      cancelButtonText ?? "Cancel",
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ),
              if (onCancel != null || cancelButtonText != null)
                const SizedBox(width: 10), // space sirf jab cancel ho
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onConfirm ??
                      () => Navigator.of(context).pop(), // ✅ default pop
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  label: Text(
                    confirmButtonText ?? "OK",
                    style: TextStyle(color: Colors.white),
                  ), // ✅ default OK
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
