import 'dart:async';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/UserRepository.dart';
import 'package:srankbazaar/service/internet_service.dart';
import 'Adset/AdsetProvider/AdsetProvider.dart';
import 'Adset/AdsetProvider/AdsetProviderHome.dart';
import 'Chat/ChatProvider.dart';
import 'Config/InternetChecker/internet_service.dart';
import 'Config/NotificationServices.dart';
import 'Constant/ConstantColor.dart';
import 'HRMS/Backend/HRSMProfileUpdate.dart';
import 'HRMS/Backend/JobHiringAddProfile.dart';
import 'HRMS/Backend/JobMyActivityProvider.dart';
import 'HRMS/Backend/ToggelProvider.dart';
import 'Notification/Backend/NotificationProvider.dart';
import 'Route/Routes.dart';
import 'Route/RoutesNames.dart';
import 'Screens/Digital/DigitalPosterPreview.dart';
import 'Screens/NewCredintial/SignupProvider.dart';
import 'Screens/ReferCoin/BackEnd/redeem_provider.dart';
import 'Screens/Services/ServicesProvider/LikeProvider.dart';
import 'Screens/Services/ServicesProvider/SaveProvider.dart';
import 'SrankBazaar.dart';
import 'Screens/AccountSetting/BackEnd/AccountProvider.dart';
import 'StateManagement/AdressProvider.dart';
import 'StateManagement/BusinessSubCategory.dart';
import 'StateManagement/BussinessProfileProvider.dart';
import 'StateManagement/CustomProvider.dart';
import 'StateManagement/CustomScrollProvider.dart';
import 'StateManagement/FilterProvider.dart';
import 'StateManagement/HomeManagement.dart';
import 'StateManagement/MainHomeProvider.dart';
import 'StateManagement/LoginProvider.dart';
import 'StateManagement/RecomendedServices.dart';
import 'StateManagement/SearchScrolprovider.dart';
import 'StateManagement/SelecetedPayment.dart';
import 'StateManagement/SelectedCategory.dart';
import 'StateManagement/ShowCaseHint.dart';
import 'StateManagement/SplashProvider.dart';
import 'StateManagement/StateProvider.dart';
import 'StateManagement/SubCategory.dart';
import 'StateManagement/SupportProvider.dart';
import 'StateManagement/ThemeProvider.dart';
import 'StateManagement/TimerProvider.dart';
import 'StateManagement/UpdateFlowChartProvider.dart';
import 'StateManagement/WebViewProvider.dart';
import 'firebase_options.dart';
import 'locale/translation_service.dart';

final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
GlobalKey<ScaffoldMessengerState>();
void main() async {


  GoogleFonts.config.allowRuntimeFetching = true;
  WidgetsFlutterBinding.ensureInitialized();
  PaintingBinding.instance.imageCache.maximumSize = 150;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 40 << 20;
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  await UserRepository.init();
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  if (!kDebugMode) {
    // Flutter framework errors
    FlutterError.onError =
        FirebaseCrashlytics.instance.recordFlutterFatalError;

    // Platform / async errors
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }
  final notificationService = NotificationServices();
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('google_fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['google_fonts'], license);
  });
  // final deepLinkService = DeepLinkService();
  // await deepLinkService.initDeepLinks();

  runApp(
    Phoenix(
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => UserProvider()),
          ChangeNotifierProvider(create: (_) => BottomNavBarProvider()),
          ChangeNotifierProvider(create: (_) => HomePageStateProvider()),
          ChangeNotifierProvider(create: (_) => NotificationProvider()),
          ChangeNotifierProvider(create: (_) => MessageCountProvider()),
          ChangeNotifierProvider(create: (_) => ChatProvider()),
          ChangeNotifierProvider(lazy: false, create: (_) => LanguageProvider()),
          ChangeNotifierProvider(create: (_) => ScrollStateProvider()),
          ChangeNotifierProvider(create: (_) => TextCarouselProvider()),
          ChangeNotifierProvider(create: (_) => SplashScreenState()),
          ChangeNotifierProvider(create: (_) => InternetProvider()),
          ChangeNotifierProvider(create: (_) => Signupprovider()),
          ChangeNotifierProvider(create: (_) => SignInProvider()),
          ChangeNotifierProvider(create: (_) => LoginState()),
          ChangeNotifierProvider(create: (_) => StateProvider()),
          ChangeNotifierProvider(create: (_) => TimerProvider()),
          ChangeNotifierProvider(create: (_) => NotificationCountProvider()),
          ChangeNotifierProvider(create: (_) => SubCategory()),
          ChangeNotifierProvider(create: (_) => RecomendedServices()),
          ChangeNotifierProvider(create: (_) => FilterProvider()),
          ChangeNotifierProvider(create: (_) => BusinessProfileProvider()),
          ChangeNotifierProvider(create: (_) => FilteredBusinessProvider()),
          ChangeNotifierProvider(create: (_) => AddressProvider()),
          ChangeNotifierProvider(create: (_) => CustomProvider()),
          ChangeNotifierProvider(create: (_) => UpdateFlowProvider()),
          ChangeNotifierProvider(create: (_) => WebViewProvider()),
          ChangeNotifierProvider(create: (_) => WebViewProviderHtml()),
          ChangeNotifierProvider(create: (_) => TabProvider()),
          ChangeNotifierProvider(create: (_) => AddBusinessCategory()),
          ChangeNotifierProvider(create: (_) => UpdateBannerProvider()),
          ChangeNotifierProvider(create: (_) => UpdateProvider()),
          ChangeNotifierProvider(create: (_) => PaymentModeProvider()),
          ChangeNotifierProvider(create: (_) => CategoryProvider()),
          ChangeNotifierProvider(create: (_) => SelectedSubCategoryProvider()),
          ChangeNotifierProvider(create: (_) => HrmsBottomNavBarProvider()),
          ChangeNotifierProvider(create: (_) => CarouselProvider()),
          ChangeNotifierProvider(create: (_) => JobSeekerProfileProvider()),
          ChangeNotifierProvider(create: (_) => JobMyActivityProvider()),
          ChangeNotifierProvider(create: (_) => JobProfileProvider()),
          ChangeNotifierProvider(create: (_) => Adsetproviderhome()),
          ChangeNotifierProvider(create: (_) => AdsetProvider()),
          ChangeNotifierProvider(create: (_) => Supportprovider()),
          ChangeNotifierProvider(create: (_) => ColorProvider()),
          ChangeNotifierProvider(create: (_) => RewardsProvider()),
          ChangeNotifierProvider(create: (_) => InternetService()),
          ChangeNotifierProvider(create: (_) => LikeProvider()),
          ChangeNotifierProvider(create: (_) => SaveProvider()),
        ],
        child: const MyApp(),
      ),
    ),
  );
  unawaited(
    notificationService.firebaseInit().catchError((Object e) {
      if (kDebugMode) {
        debugPrint('NotificationServices init error: $e');
      }
    }),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;
        // final theme = isDarkMode
        //     ? ThemeData.dark()
        //     : ThemeData(
        //   appBarTheme: AppBarTheme(
        //     backgroundColor: CustomColor.backgroundBar.withOpacity(0.7),
        //     elevation: 0,
        //   ),
        //   scaffoldBackgroundColor: Colors.transparent,
        // );

        final theme = isDarkMode
            ? ThemeData.dark()
            : ThemeData(
                appBarTheme:
                    AppBarTheme(backgroundColor: CustomColor.backgroundBar));

        return GetMaterialApp(
          navigatorObservers: [
            FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
          ],
          enableLog: kDebugMode,
          smartManagement: SmartManagement.full,
          debugShowCheckedModeBanner: false,
          title: 'SrankBazaar',
          translations: TranslationService(),
          locale: languageProvider.locale,
          fallbackLocale: const Locale('en', 'US'),
          theme: theme,
          initialRoute: Routes.splash,
          getPages: AppRoutes.routes,
          builder: (context, child) {
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.dark,
                systemNavigationBarIconBrightness: Brightness.dark,
                systemNavigationBarDividerColor: null,
              ),
              child: child!,
            );
          },
        );
      },
    );
  }
}

//
// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:srankbazaar/StateManagement/Login/screens/splash_screen.dart';
//
// // Defining Custom Colors
// Color primary = Color(0xff072227);
// Color secondary = Color(0xff35858B);
// Color primaryLight = Color(0xff4FBDBA);
// Color secondaryLight = Color(0xffAEFEFF);
//
// // Custom Color Defining for ThemeData
// class pallette {
//   static const MaterialColor primary =
//   const MaterialColor(0xff072227, const <int, Color>{});
// }
//
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp();
//
//   runApp(new MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: "Student Login Application",
//       theme: ThemeData(
//         primarySwatch: Colors.blueGrey,
//       ),
//       home: new splash_screen()));
// }
//
// class Home extends StatelessWidget {
//   const Home({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         backgroundColor: primary,
//         title: Text("Home Page"),
//         actions: [
//           IconButton(
//             icon: Icon(Icons.info),
//             onPressed: () {
//               showAlertDialog(context);
//             },
//           )
//         ],
//       ),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               child: Image(
//                 image: AssetImage("images/logo.png"),
//                 width: 105,
//                 height: 105,
//               ),
//             ),
//             Container(
//               margin: const EdgeInsets.fromLTRB(0, 10, 0, 0),
//               child: Text(
//                 "Welcome to\nStudent Login Portal",
//                 textAlign: TextAlign.center,
//                 style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.all(10.0),
//               child: Container(
//                 // child: ButtonTheme(
//                 //   minWidth: 200,
//                 //   child: RaisedButton(
//                 //     textColor: Colors.white,
//                 //     color: primary,
//                 //     child: Text("Logout",
//                 //         style: TextStyle(
//                 //             fontSize: 12, fontWeight: FontWeight.bold)),
//                 //     onPressed: () {
//                 //       logout(context);
//                 //       Fluttertoast.showToast(msg: "Logged Out!");
//                 //     },
//                 //     shape: new RoundedRectangleBorder(
//                 //       borderRadius: new BorderRadius.circular(30.0),
//                 //     ),
//                 //   ),
//                 // ),
//               ),
//             ),
//             Container(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.end,
//                 children: [
//                   Text(
//                     "A sutdent login/register application\n"
//                         "with firebase authentication",
//                     textAlign: TextAlign.center,
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // Creating a Logout Function
//   Future<void> logout(BuildContext context) async {
//
//   }
//
// // Creating an Alert Dialog for the Info button in App Bar
//   showAlertDialog(BuildContext context) {
//     // Setting up the button
//     Widget okButton = TextButton(
//       child: Text("Ok"),
//       onPressed: () {
//         Navigator.pop(context);
//       },
//     );
//
//     // Set up the Alert Dialog
//     AlertDialog alertDialog = AlertDialog(
//       title: Text("Student Login Application"),
//       content: Text(
//           "This is the simple Student login application with firebase authentication\n"
//               "\nDeveloped by\n"
//               "Ruban Gino Singh - URK20CS2001\n"
//               "Joewin Sam - URK20CS1054\n"
//               "Magrin Fenisha - URK20CS1042\n"
//               "Jerusha - URK20CS1035\n"),
//       actions: [okButton],
//     );
//
//     // Show the Dialog
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return alertDialog;
//       },
//     );
//   }
// }
