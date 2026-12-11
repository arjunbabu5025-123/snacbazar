const String serverURL = "https://srankbazaar.com/API/";
// const String serverURL = "https://uatsrankbazaar.in/API/";

class ApiUrl {
  // Base URL
  static const String url = "https://srankbazaar.com";
  // static const String url = "https://uatsrankbazaar.in";
  static const String pathUrl = "/api";
  static const String baseUrl = "$url$pathUrl";

  // ---------------- REGISTER ----------------
  static const String registerSendOtp = "$baseUrl/register/send-otp";
  static const String registerVerifyOtp = "$baseUrl/register/verify-otp";
  static const String completeRegister = "$baseUrl/register/complete";

  // ---------------- LOGIN ----------------
  static const String loginSendOtp = "$baseUrl/login";
  static const String loginVerifyOtp = "$baseUrl/verify-otp";

  // ---------------- USER ----------------
  static const String editProfile = "$baseUrl/API/v1/EditProfile.php";

  static const String logout = "$baseUrl/logout";

// ---------------- BUSINESS CONSULTATION ----------------
  static const String applyConsultation = "$baseUrl/apply-consultation";
}
