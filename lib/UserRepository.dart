import 'package:shared_preferences/shared_preferences.dart';
import 'Constant/ConstantString.dart';

class UserRepository {
  static late SharedPreferences prefs;

  static Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
  }

  // 🔒 FCM
  static String? getFCM() => prefs.getString(FCM);
  static Future<void> setFCM(String fcm) => prefs.setString(FCM, fcm);

  // 👤 SUID
  static String? getSUID() => prefs.getString(SUID);
  static Future<void> setSUID(String user) => prefs.setString(SUID, user);

  static String? getToken() => prefs.getString(TOKEN);
  static Future<void> setToken(String user) => prefs.setString(TOKEN, user);

  // 🌍 District
  static String? getDistrict() => prefs.getString(DIST);
  static Future<void> setDistrict(String dist) => prefs.setString(DIST, dist);
  static Future<void> clearDistrict() => prefs.remove(DIST);
  // 🌎 State
  static String? getState() => prefs.getString(STAT);
  static Future<void> setState(String stat) => prefs.setString(STAT, stat);
  static Future<void> clearState() => prefs.remove(STAT);
  // 👨‍💻 User
  static String? getUser() => prefs.getString(USER);
  static Future<void> setUser(String suid) => prefs.setString(USER, suid);

  // 🌐 Language
  static String? getLanguage() => prefs.getString(PREF_LANGUAGE);
  static Future<void> setLanguage(String lang) =>
      prefs.setString(PREF_LANGUAGE, lang);

  // 📧 Email
  static String? getEmail() => prefs.getString(PREF_EMAIL);
  static Future<void> setEmail(String email) =>
      prefs.setString(PREF_EMAIL, email);

  // 🔗 Server URL
  static String? getServerUrl() => prefs.getString(PREF_URL);
  static Future<void> setServerUrl(String url) =>
      prefs.setString(PREF_URL, url);

  // 🔐 Password
  static String? getPassword() => prefs.getString(PREF_PASSWORD);
  static Future<void> setPassword(String password) =>
      prefs.setString(PREF_PASSWORD, password);

  // 🏢 Business ID for Add flow
  static String? getBusinessIdAdd() => prefs.getString(GETADDBUSINESS);
  static Future<void> setBusinessIdAdd(String businessId) =>
      prefs.setString(GETADDBUSINESS, businessId);
  static Future<void> clearBusinessIdAdd() => prefs.remove(GETADDBUSINESS);

  // 🧾 Pending Draft Token & Form Draft Snapshots (Process-Death Recovery)
  static String? getPendingDraftToken() => prefs.getString(PENDING_DRAFT_TOKEN);
  static Future<void> setPendingDraftToken(String token) =>
      prefs.setString(PENDING_DRAFT_TOKEN, token);
  static Future<void> clearPendingDraftToken() =>
      prefs.remove(PENDING_DRAFT_TOKEN);

  static String? getPendingBusinessDraftJson() =>
      prefs.getString(PENDING_BUSINESS_DRAFT);
  static Future<void> setPendingBusinessDraftJson(String jsonStr) =>
      prefs.setString(PENDING_BUSINESS_DRAFT, jsonStr);
  static Future<void> clearPendingBusinessDraftJson() =>
      prefs.remove(PENDING_BUSINESS_DRAFT);

  static String? getPendingMediaContextJson() =>
      prefs.getString(PENDING_MEDIA_CONTEXT);
  static Future<void> setPendingMediaContextJson(String jsonStr) =>
      prefs.setString(PENDING_MEDIA_CONTEXT, jsonStr);
  static Future<void> clearPendingMediaContextJson() =>
      prefs.remove(PENDING_MEDIA_CONTEXT);

  static String? getPendingAdsetDraftJson() =>
      prefs.getString(PENDING_ADSET_DRAFT);
  static Future<void> setPendingAdsetDraftJson(String jsonStr) =>
      prefs.setString(PENDING_ADSET_DRAFT, jsonStr);
  static Future<void> clearPendingAdsetDraftJson() =>
      prefs.remove(PENDING_ADSET_DRAFT);

  static String? getPendingBusinessSuccessOrder() =>
      prefs.getString(PENDING_BUSINESS_SUCCESS_ORDER);
  static Future<void> setPendingBusinessSuccessOrder(String orderId) =>
      prefs.setString(PENDING_BUSINESS_SUCCESS_ORDER, orderId);
  static Future<void> clearPendingBusinessSuccessOrder() =>
      prefs.remove(PENDING_BUSINESS_SUCCESS_ORDER);

  static Future<void> reloadPrefs() => prefs.reload();
  static String? getPendingRazorpayNativeReply() =>
      prefs.getString(PENDING_RZP_NATIVE_REPLY);
  static Future<void> clearPendingRazorpayNativeReply() =>
      prefs.remove(PENDING_RZP_NATIVE_REPLY);

  // 🧑‍💼 Job About Step
  static String? getJobAbout() => prefs.getString(GETJOBABOUT);
  static Future<void> setJobAbout(String step) =>
      prefs.setString(GETJOBABOUT, step);
  // 🧑‍💼 Job About Step
  static String? getYouTubeID() => prefs.getString(YOUTUBE);
  static Future<void> setYouTubeID(String step) =>
      prefs.setString(YOUTUBE, step);

  // 🚪 Logout
  static Future<void> doLogout() async => await prefs.clear();
}
