import '../HRMS/Frontend/JobHiringAdd.dart';
import '../MiddleWare/Auth.dart';
import '../Screens/Home/MainHome.dart' show MainPage;
import '../Screens/NewCredintial/sign_in.dart';
import '../Screens/NewCredintial/sign_up.dart';
import '../Screens/ReferCoin/RedeemHistory.dart';
import '../Screens/ReportProblemPage.dart';
import '../Screens/Splash.dart';
import '../Screens/YouTube/YoutubeHome.dart';
import '../Utils.dart';
import 'RoutesNames.dart';
import 'package:get/get.dart';
import '../Comptech.dart';

class AppRoutes {
  static final routes = [
    // Authentication
    GetPage(name: Routes.splash, page: () => SplashScreen()),
    // GetPage(name: Routes.login, page: () => const Login()),
    // GetPage(name: Routes.registration, page: () => const Signup(), middlewares: [RegistrationMiddleware()]),

    // Main

    GetPage(name: Routes.login, page: () => SignIn()),
    GetPage(
        name: Routes.registration,
        page: () => SignUp(),
        middlewares: [RegistrationMiddleware()]),

    GetPage(name: Routes.home, page: () => MainPage()),
    GetPage(name: Routes.account, page: () => Account()),
    GetPage(name: Routes.myProfile, page: () => const UpdateProfileForm()),

    // Static Pages
    GetPage(name: Routes.condition, page: () => const Terms_Conditions()),
    GetPage(
        name: Routes.refund, page: () => const CancellationRefundPolicyPage()),
    GetPage(name: Routes.appSettings, page: () => const AppSettings()),

    // Location & Search
    GetPage(name: Routes.location, page: () => const CurrentLocationScreen()),
    GetPage(name: Routes.searchScreen, page: () => SearchScreen()),

    // Content Listing
    GetPage(name: Routes.viewAll, page: () => ViewAll()),
    GetPage(name: Routes.subViewAll, page: () => SubViewAll()),
    GetPage(name: Routes.servicesPage, page: () => ServicesPage()),
    // Business
    GetPage(name: Routes.addBusinessDetails, page: () => AddBusinessDetails()),
    GetPage(name: Routes.addBusinessList, page: () => AddBusinessList()),
    GetPage(
        name: Routes.myBusinessDetails, page: () => const MyBusinessDetails()),
    GetPage(
        name: Routes.showBusinessDetails,
        page: () => const ShowBusinessDetails()),
    GetPage(name: Routes.businessCardScreen, page: () => BusinessCardScreen()),
    GetPage(
        name: Routes.businessCertificate,
        page: () => const BusinessCertificate()),
    GetPage(name: Routes.business, page: () => Business()),
    GetPage(name: Routes.myBusiness, page: () => const MyBusiness()),
    GetPage(name: Routes.youTube, page: () => const Youtubehome()),
    // PDF
    GetPage(name: Routes.pdfView, page: () => const PdfViewerScreen()),
    // Digital Posters
    GetPage(name: Routes.digitalPoster, page: () => const DigitalPoster()),
    GetPage(
        name: Routes.digitalPosterList, page: () => const DigitalPosterList()),
    GetPage(
        name: Routes.digitalPosterPreview, page: () => DigitalPosterPreview()),
    GetPage(name: Routes.digitVisitingCard, page: () => DigitVisitingCard()),

    // HRMS
    GetPage(
        name: Routes.humanResource, page: () => const HumanResourceMainPage()),
    GetPage(name: Routes.hrmsBusinessAdd, page: () => const HRMSBusinessAdd()),
    GetPage(name: Routes.showJobDetails, page: () => Showjobdetails()),
    GetPage(name: Routes.hrmsSearch, page: () => Hrmssearchpage()),

    // Support & Offers
    GetPage(name: Routes.supportCenter, page: () => Supportcenter()),
    GetPage(name: Routes.reportProblem, page: () => ReportProblemPage()),
    GetPage(name: Routes.offers, page: () => UserOffer()),

    // Job Hiring
    GetPage(name: Routes.jobHiring, page: () => Jobhiring()),
    GetPage(name: Routes.jobHiringAdd, page: () => Jobhiringadd()),
    GetPage(name: Routes.jobHiringDetails, page: () => JobDetailPage()),
    GetPage(
        name: Routes.jobHiringAppliedStatus,
        page: () => Jobhiringappliedstatus()),

    // Adsets
    GetPage(name: Routes.adsetHome, page: () => Adsethomepage()),
    GetPage(name: Routes.adsetUpload, page: () => const AdsetUploadPage()),
    GetPage(name: Routes.adsetHistory, page: () => const AdsetHistoryPage()),
    GetPage(
        name: Routes.showAdSetDetails, page: () => const ShowAdSetDetails()),

    // Chat & Notification
    GetPage(name: Routes.chat, page: () => ChatPage()),
    GetPage(name: Routes.notification, page: () => NotificationPage()),

    // Policies
    GetPage(name: Routes.policy, page: () => Webviewshow()),

    // Refer & Rewards
    GetPage(name: Routes.refer, page: () => RewardsPage()),
    GetPage(name: Routes.referRedeem, page: () => RedeemHistoryPage()),

    GetPage(
        name: Routes.serverMaintenance, page: () => ServerMaintenancePage()),
  ];
}
