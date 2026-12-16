import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../Route/RoutesNames.dart';
import '../../../UserRepository.dart';

/// Tracks order IDs whose Step 1 Complete dialog has already been displayed
/// in the current app process so duplicate callbacks/reconciliations never
/// stack a second dialog.
final Set<String> _shownBusinessSuccessOrderIds = <String>{};
bool _isSuccessDialogCurrentlyVisible = false;

void navigateToMyBusinessAfterListing() {
  Get.until((route) => route.settings.name == Routes.business || route.isFirst);
  Get.toNamed(
    Routes.myBusiness,
    arguments: const {'/fromPaymentSuccess': true},
  );
}

/// Shows the "Step 1 Complete!" Add Business popup at most once per [orderId],
/// clearing any active blocking overlays first and navigating cleanly to
/// My Business on dismiss.
Future<void> showBusinessStep1CompleteDialog(
  BuildContext context, {
  String? orderId,
}) async {
  final normalizedOrderId = (orderId ?? '').trim();
  if (normalizedOrderId.isNotEmpty &&
      _shownBusinessSuccessOrderIds.contains(normalizedOrderId)) {
    await UserRepository.clearPendingBusinessSuccessOrder();
    return;
  }
  if (_isSuccessDialogCurrentlyVisible || !context.mounted) return;

  // Dismiss any stale GetX overlay/Progressbar before presenting success popup.
  if (Get.isDialogOpen ?? false) {
    try {
      Get.back<void>();
    } catch (_) {}
  }
  if (!context.mounted) return;

  _isSuccessDialogCurrentlyVisible = true;
  if (normalizedOrderId.isNotEmpty) {
    _shownBusinessSuccessOrderIds.add(normalizedOrderId);
  }
  await UserRepository.clearPendingBusinessSuccessOrder();

  if (!context.mounted) {
    _isSuccessDialogCurrentlyVisible = false;
    return;
  }

  try {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        void closeAndNavigate() {
          if (dialogContext.mounted) {
            Navigator.of(dialogContext).pop();
          }
          navigateToMyBusinessAfterListing();
        }

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          backgroundColor: Colors.white,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: const Color(0xFFEAF7EE),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_box,
                      color: Color(0xFF1F8A4C),
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Step 1 Complete!',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: closeAndNavigate,
                      borderRadius: BorderRadius.circular(20),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.close,
                          size: 20,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: Color(0xFF4A4A4A),
                        ),
                        children: [
                          TextSpan(text: 'Dear Business User,\n'),
                          TextSpan(
                            text:
                                'Your business has been partially submitted to SrankBazaar and is now under review.\n',
                          ),
                          TextSpan(
                            text:
                                'Our team will review your details and verify your business in 24-72 working hours.\n\n',
                          ),
                          TextSpan(text: 'Please go to the '),
                          TextSpan(
                            text: 'My Business',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF222222),
                            ),
                          ),
                          TextSpan(
                            text:
                                ' menu and complete your profile by filling in the remaining details.\n\n',
                          ),
                          TextSpan(
                            text: 'Thanks for choosing us as a Digital Partner.\n',
                          ),
                          TextSpan(
                            text: 'Team SrankBazaar',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF222222),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: closeAndNavigate,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B8A4B),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 10,
                          ),
                          shape: const StadiumBorder(),
                        ),
                        child: const Text(
                          'Close',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  } finally {
    _isSuccessDialogCurrentlyVisible = false;
  }
}
