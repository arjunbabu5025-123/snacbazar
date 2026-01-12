import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:rate_my_app/rate_my_app.dart';

class AppRating {
  Future<void> rateApp(BuildContext context) async {
    final RateMyApp rateMyApp = RateMyApp(
      preferencesPrefix: 'rateMyApp_',
      minDays: 2,
      minLaunches: 2,
      remindDays: 7,
      remindLaunches: 1,
      googlePlayIdentifier: 'com.SrankBazaar.BusinessListing',
      appStoreIdentifier: '6748201859',
    );

    await rateMyApp.init();
    if (!context.mounted) return;

    if (rateMyApp.shouldOpenDialog) {
      rateMyApp.showRateDialog(
        context,
        title: 'enjoy_our_app'.tr,
        message:
            'rate_app_message'.tr,
        rateButton: 'rate_now'.tr,
        noButton: 'no_thanks'.tr,
        laterButton: 'maybe_later'.tr,
        listener: (button) {
          switch (button) {
            case RateMyAppDialogButton.rate:
              if (kDebugMode) print('user_clicked_rate'.tr);
              break;
            case RateMyAppDialogButton.later:
              if (kDebugMode) print('user_clicked_later'.tr);
              break;
            case RateMyAppDialogButton.no:
              if (kDebugMode) print('user_clicked_no'.tr);
              break;
          }
          return true;
        },
        dialogStyle: const DialogStyle(
          titleAlign: TextAlign.center,
          messageAlign: TextAlign.center,
          messagePadding: EdgeInsets.only(bottom: 20),
        ),
        onDismissed: () =>
            rateMyApp.callEvent(RateMyAppEventType.laterButtonPressed),
      );
    }
  }
}
