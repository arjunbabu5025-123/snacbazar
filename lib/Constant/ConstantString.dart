const String uatUrl = "https://ps-production.com/API/";
const String postal = "http://www.postalpincode.in/api/pincode/";
const String playStore =
    "https://play.rajkumaar.co.in/json?id=com.SrankBazaar.BusinessListing";
const String playStoreLink =
    "https://play.google.com/store/apps/details?id=com.SrankBazaar.BusinessListing";
// ignore: constant_identifier_names
const String AppStore =
    "https://apps.apple.com/in/app/srankbazaar/id6748201859";
const String AppStoreLink =
    'https://itunes.apple.com/lookup?bundleId=com.SrankBazaar.BusinessListing&country=in';
const String otpUrl1 =
    "https://sms.staticking.com/index.php/smsapi/httpapi/?secret=zacP8iqATzs8h5w75EFt&sender=SNKBZR&tempid=1707172491556779529&receiver=";
const String otpUrl2 =
    "&route=TA&msgtype=1&sms=OTP to login at SrankBazaar is ";
const String otpUrl3 =
    ". Expire in 60 seconds. Please do not share to any one. Regards, Team SrankBazaar.";
// ignore: constant_identifier_names
const String OtpCondition =
    "I hereby provide my consent to receive emails, SMS, phone calls, WhatsApp messages, and other communication from Srank Bazaar in order to understand about SrankBazaar services, offerings, promotions, and other related information.";
const String accountDeletion =
    'Dear Business User,\n\nYour account delete request completed successfully.\nOur team will verify your request in 24-72 working hours and proceed with deletion once verification is complete.\nThanks for choosing us as a Digital Partner.\n\nTeam SrankBazaar';
const String Equiry = 'Enquiry submitted successfully!';
// ignore: constant_identifier_names
const SUID = "token";
const TOKEN = "token-server";
const FCM = "fcm";
const DIST = "dist";
const STAT = "stat";
const USER = "user";
const PREF_LANGUAGE = "language";
const PREF_EMAIL = "email";
const PREF_PASSWORD = "password";
const GETADDBUSINESS = "addBusiness";
const GETJOBABOUT = "getjobabout";
const YOUTUBE = "youtube";
const DEFAULTAPP = "defaultapp";
const PREF_URL = "url";
const SignupMess =
    'First time here? \n\nClick on SignUp to create an account and get started with the Dashboard.';
const LoginMess =
    'First time logging in? \n\nClick on Login to access your account and view the Dashboard.';
const int dbVersion = 6;


class Items {
  final String img;
  final String title;
  final String subTitle;
  Items({
    required this.img,
    required this.title,
    required this.subTitle,
  });
}

List<Items> listOfItems = [
  Items(
    img: "assets/images/AdsetBanner/1.jpg",
    title: "Business Listing Platform",
    subTitle:
        "India's Business Listing Application\nfor B2B and B2C. Manufacturer, Trader, Seller, "
        "Start-up, Entrepreneur, MSME, Service Providers, Shop, and all small and medium categories.",
  ),
  Items(
    img: "assets/images/AdsetBanner/2.jpg",
    title: "Advertise your Brand at SrankBazaar AdSet.",
    subTitle:
        "Upload your Brand, Business and Image Banner\nto make publicity among the local people\n"
        "of your Choice District and States in India.",
  ),
  Items(
    img: "assets/images/AdsetBanner/3.jpg",
    title: "Use Features at SrankBazaar Application.",
    subTitle:
        "Download the SrankBazaar App and start Using Many features\nlike Digital Poster, Digital Business Card, "
        "Visiting Card, Website, etc.",
  ),
];

List<String> homeSearchData = [
  'business',
  'company',
  'startUp',
  'traders',
  'manufacturer',
  'serviceProvider'
];
List<String> hrmsSearchData = [
  'job_tiles',
  'skills_S',
  'location_S',
  'and_more',
];

const String appLink =
    'https://play.google.com/store/apps/details?id=com.SrankBazaar.BusinessListing';

const String message = '''
🚀 Discover the *SrankBazaar* App — Your All-in-One Business Platform!

✅ 100% FREE — No hidden charges. All features are available at zero cost!
🔥 Everything you see in the app is completely FREE — forever!

📌 Key Features:
• 🏢 List Your Business Online  
• 🎨 Design Stunning Digital Posters  
• 💼 Create Smart Digital Visiting Cards  
• 👔 Post & Apply for Jobs via HRMS
$appLink
''';


final String dialogTitle = "🎉 Congratulations!";
final String dialogMessage = """
Dear Business User,

Your business listing has been successfully submitted! Our team will review your submission within 24–72 working hours. Once the verification is complete, your listing will be approved and live.

Thank you for choosing SrankBazaar as your trusted digital partner.

— The SrankBazaar Team
""";