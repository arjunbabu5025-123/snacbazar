// import 'package:flutter/cupertino.dart';
// import 'package:flutter/foundation.dart';
// import 'package:rate_my_app/rate_my_app.dart';
//
// class AppRating {
//   Future<void> rateApp(BuildContext context) async {
//     final RateMyApp rateMyApp = RateMyApp(
//       preferencesPrefix: 'rateMyApp_',
//       minDays: 2,
//       minLaunches: 2,
//       remindDays: 7,
//       remindLaunches: 1,
//       googlePlayIdentifier: 'com.SrankBazaar.BusinessListing',
//       appStoreIdentifier: '6748201859',
//     );
//
//     await rateMyApp.init();`
//     if (!context.mounted) return;
//
//     if (rateMyApp.shouldOpenDialog) {
//       rateMyApp.showRateDialog(
//         context,
//         title: 'Enjoy Our App',
//         message:
//             'If you enjoy using this app,app please take a moment to rate it. Your feedback helps us improve!',
//         rateButton: 'RATE NOW',
//         noButton: 'NO THANKS',
//         laterButton: 'MAYBE LATER',
//         listener: (button) {
//           switch (button) {
//             case RateMyAppDialogButton.rate:
//               if (kDebugMode) print('User clicked RATE');
//               break;
//             case RateMyAppDialogButton.later:
//               if (kDebugMode) print('User clicked MAYBE LATER');
//               break;
//             case RateMyAppDialogButton.no:
//               if (kDebugMode) print('User clicked NO THANKS');
//               break;
//           }
//           return true;
//         },
//         dialogStyle: const DialogStyle(
//           titleAlign: TextAlign.center,
//           messageAlign: TextAlign.center,
//           messagePadding: EdgeInsets.only(bottom: 20),
//         ),
//         onDismissed: () =>
//             rateMyApp.callEvent(RateMyAppEventType.laterButtonPressed),
//       );
//     }
//   }
// }
