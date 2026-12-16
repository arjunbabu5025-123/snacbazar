import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:path/path.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:http_parser/http_parser.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:srankbazaar/Constant/url_endpint.dart';
import 'package:srankbazaar/Model/Dynamic/BusinessImage.dart';
import 'package:srankbazaar/UserRepository.dart';
import 'service/api_client.dart';
import 'utils/json_parsers.dart';
import 'Adset/Model/AdSetUpload.dart';
import 'Chat/Model/InserChat.dart';
import 'Config/Validation.dart';
import 'Constant/ConstantString.dart';
import 'CustomFunction.dart';
import 'Database/DBHelper.dart';
import 'HRMS/Backend/Model/JobApplicationModel.dart';
import 'HRMS/Backend/Model/JobHiringModel.dart';
import 'HRMS/Backend/Model/JobSeekerProfile.dart';
import 'Model/Dynamic/BusinessProfile.dart';
import 'Model/Dynamic/OfferProduct.dart';
import 'Model/Dynamic/PostershowDigital.dart';
import 'Model/Dynamic/User.dart';
import 'Model/Dynamic/UserProfile.dart';
import 'Model/Dynamic/hoursModel.dart';
import 'RenderWidget/CustomRender.dart';
import 'Screens/AccountSetting/BackEnd/AccountProvider.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'StateManagement/AdressProvider.dart';
import 'StateManagement/UpdateFlowChartProvider.dart';
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';

class AuthStore {
  static String? token; // login ke baad set karo
}

class BusinessDraftResponse {
  final bool success;
  final int statusCode;
  final String? draftToken;
  final String? businessId;
  final String? message;

  const BusinessDraftResponse({
    required this.success,
    required this.statusCode,
    this.draftToken,
    this.businessId,
    this.message,
  });
}

class BusinessPaymentOrderResponse {
  final bool success;
  final int statusCode;
  final String? key;
  final String? orderId;
  final int? amount;
  final String currency;
  final String? businessId;
  final String? message;

  const BusinessPaymentOrderResponse({
    required this.success,
    required this.statusCode,
    this.key,
    this.orderId,
    this.amount,
    this.currency = 'INR',
    this.businessId,
    this.message,
  });
}

class BusinessPaymentVerifyResponse {
  final bool success;
  final int statusCode;
  final String? message;
  final String? businessId;

  const BusinessPaymentVerifyResponse({
    required this.success,
    required this.statusCode,
    this.message,
    this.businessId,
  });
}

class _CompletionCacheEntry {
  final int value;
  final DateTime fetchedAt;

  const _CompletionCacheEntry(this.value, this.fetchedAt);
}

class SrankBazaar {
  static String? get accessToken {
    if (AuthStore.token != null && AuthStore.token!.isNotEmpty) {
      return AuthStore.token;
    }
    final stored = UserRepository.getToken();
    if (stored != null && stored.isNotEmpty) {
      AuthStore.token = stored;
    }
    return AuthStore.token;
  }

  static Map<String, String> get headers {
    final h = {
      "Content-Type": "application/json",
      "Accept": "application/json",
    };
    final token = accessToken;
    if (token != null && token.isNotEmpty) {
      h["Authorization"] = "Bearer $token";
    }
    return h;
  }

  static final Map<String, Future<int>> _completionInFlight = {};
  static final Map<String, _CompletionCacheEntry> _completionCache = {};
  static final Map<String, Future<http.Response?>> _pincodeInFlight = {};
  static final Map<String, http.Response> _pincodeMemoryCache = {};
  static final Expando<bool> _uploadedBatchItem = Expando<bool>('uploaded');

  static void invalidateBusinessCompletionCache([String? businessId]) {
    if (businessId != null) {
      _completionCache.remove(businessId);
      _completionInFlight.remove(businessId);
    } else {
      _completionCache.clear();
      _completionInFlight.clear();
    }
  }

  static Future<int> businessCompletion({
    required String buid,
    bool forceRefresh = false,
  }) async {
    if (buid.isEmpty) return 0;
    final cached = _completionCache[buid];
    if (!forceRefresh &&
        cached != null &&
        DateTime.now().difference(cached.fetchedAt) <
            const Duration(minutes: 2)) {
      return cached.value;
    }
    final inFlight = _completionInFlight[buid];
    if (!forceRefresh && inFlight != null) {
      return inFlight;
    }

    final future = () async {
      try {
        final url = Uri.parse(
          'https://srankbazaar.com/API/business_profile_completion_check.php?business_id=$buid',
        );

        final response = await ApiClient.instance.get(url);

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final pct = (data["completion_percentage"] as num?)?.toInt() ?? 0;
          _completionCache[buid] = _CompletionCacheEntry(pct, DateTime.now());
          return pct;
        } else {
          if (kDebugMode) {
            debugPrint("businessCompletion HTTP Error: ${response.statusCode}");
          }
          return 0;
        }
      } catch (e) {
        ApiClient.instance.logError('businessCompletion', e);
        return 0;
      } finally {
        _completionInFlight.remove(buid);
      }
    }();

    _completionInFlight[buid] = future;
    return future;
  }

  // ============================
  // Central 401 Handler
  // ============================
  static Future<void> _handleResponse(http.Response response) async {
    if (response.statusCode == 401) {
      AuthStore.token = null;
      UserRepository.doLogout();
      SrankBazaar.logout();
      await DBHelper.getInstance.clearDatabaseOnLogout();
      Get.offAllNamed('/'); // Auto logout
    }
  }

  // ============================
  // IMAGE API (FIXED)
  // ============================
  static Future<Uint8List> getBytesFromUrl(
    String imageUrl, {
    int width = 100,
  }) async {
    final response = await ApiClient.instance.get(
      Uri.parse(imageUrl),
      timeout: ApiClient.externalTimeout,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load image');
    }

    final Uint8List bytes = response.bodyBytes;

    final ui.Codec codec =
        await ui.instantiateImageCodec(bytes, targetWidth: width);
    final ui.FrameInfo frameInfo = await codec.getNextFrame();
    final ByteData? byteData =
        await frameInfo.image.toByteData(format: ui.ImageByteFormat.png);

    return byteData!.buffer.asUint8List();
  }

  // ============================
  // WEATHER API (FIXED)
  // ============================
  static Future<http.Response?> weather({
    required String lat,
    required String lon,
  }) async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&hourly=temperature_2m,relative_humidity_2m,wind_speed_10m&current_weather=true&timezone=auto',
    );

    try {
      final response = await ApiClient.instance.get(
        url,
        headers: const {"Accept": "application/json"},
        timeout: ApiClient.externalTimeout,
      );

      if (response.statusCode == 200) {
        return response;
      }
    } catch (e) {
      debugPrint("Weather API error: $e");
    }
    return null;
  }

  // ============================
  // CHAMPION UPDATE (FIXED)
  // ============================
  static Future<http.Response?> championUpdate({
    required String businessId,
    String? clickedSrankId,
    String? callSrankId,
    String? enquirySrankId,
  }) async {
    try {
      final Map<String, dynamic> body = {
        "business_id": businessId,
      };

      if (clickedSrankId != null) body["clicked_srank_id"] = clickedSrankId;
      if (callSrankId != null) body["call_srank_id"] = callSrankId;
      if (enquirySrankId != null) body["enquiry_srank_id"] = enquirySrankId;

      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}campaign.php'),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        return response;
      }
    } catch (e) {
      debugPrint("Champion update error: $e");
    }
    return null;
  }
  // Save Api Api

  static Future<http.Response?> saveFetchBusiness(
    String businessId,
  ) async {
    try {
      final body = {
        "business_id": businessId,
        "srank_id": UserRepository.getSUID(),
      };

      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}save_business_api.php'),
        body: jsonEncode(body),
        headers: headers,
      );

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        return response;
      } else {
        debugPrint("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error making the request: $e");
    }
    return null;
  }

  static Future<http.Response?> likeFetchBusiness(String businessId,
      {bool mode = true}) async {
    try {
      final body = {
        "business_id": businessId,
        "srank_id": UserRepository.getSUID(),
        if (mode) "mode": "status", // सिर्फ तब जाएगा जब mode true हो
      };

      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}like_api.php'),
        body: jsonEncode(body),
        headers: headers,
      );

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        return response;
      } else {
        debugPrint("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error making the request: $e");
    }
    return null;
  }

  // Leading ------------------
  static Future<http.Response?> campaignRecord(String bussinesId) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}campaign_record.php'),
        body: jsonEncode({"business_id": bussinesId}),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return response; // Notify listeners that the user data is updated
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ("Error making the request: $e");
      return null;
    }
    return null;
  }

  // Refer--------------------------------

  static Future<http.Response?> redeemPoints(
      String srankId, String referBonaz) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}redeem.php'),
        body: jsonEncode({"srank_id": srankId, "purpose": referBonaz}),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return response; // Notify listeners that the user data is updated
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ("Error making the request: $e");
      return null;
    }
    return null;
  }

  static Future<http.Response?> redeemRecord() async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}redeem_record.php'),
        body:
            jsonEncode(<String, dynamic>{"srank_id": UserRepository.getSUID()}),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return response; // Notify listeners that the user data is updated
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ("Error making the request: $e");
      return null;
    }
    return null;
  }

  static Future<http.Response?> sendNotificationToUser({
    required String userId,
    required String title,
    required String body,
  }) async {
    try {
      // 🔹 Step 1: User ke FCM Token ko fetch karo
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}details.php'),
        headers: headers,
        body: jsonEncode(<String, dynamic>{"id": userId}),
      );

      if (response.statusCode != 200) {
        return response;
      }

      final Map<String, dynamic> responseBody = jsonDecode(response.body);
      if (responseBody['status'] != true || responseBody['data'] == null) {
        return response;
      }

      final String fcmToken = responseBody['data']['fcm'] ?? "";
      if (fcmToken.isEmpty) {
        return response;
      }

      // 🔹 Step 2: Firebase Access Token fetch karo
      final tokenResponse = await ApiClient.instance.get(
        Uri.parse('https://srankbazaar.com/API/v1/get_firebase_token.php'),
      );

      if (tokenResponse.statusCode != 200) {
        return response;
      }

      final tokenData = jsonDecode(tokenResponse.body);
      final accessToken = tokenData['access_token'];
      final firebaseUrl = Uri.parse(
        'https://fcm.googleapis.com/v1/projects/srankbazaar-9334b/messages:send',
      );
      final data = {
        "message": {
          "token": fcmToken,
          "notification": {
            "title": title,
            "body": body,
          }
        }
      };

      final response2 = await ApiClient.instance
          .post(firebaseUrl, body: jsonEncode(data), headers: {
        "Content-Type": "application/json; charset=UTF-8",
        "Authorization": "Bearer $accessToken",
      });
      return response2;
    } catch (e) {}
    return null;
  }

  static Future<http.Response?> editProfile({
    UserProfileUpdate? updatedProfile,
    List<int>? profilePictureBytes,
    String? fcmToken,
    String? verifyEmail,
  }) async {
    try {
      final userId = UserRepository.getSUID();

      if (userId == null || userId.isEmpty) {
        debugPrint("❌ User ID not found.");
        showCustomSnackBar("❌", "User not logged in");
        return null;
      }

      final uri = Uri.parse('https://srankbazaar.com/API/v1/EditProfile.php');
      final request = http.MultipartRequest('POST', uri);

      // HEADERS
      request.headers.addAll(headers);

      // FIELDS
      final fields = {'userId': userId};

      if (updatedProfile != null) {
        fields.addAll(updatedProfile.toMap(userId, verifyEmail: verifyEmail));
      }

      if (fcmToken?.isNotEmpty == true) {
        fields['fcm'] = fcmToken!;
      }

      if (verifyEmail?.isNotEmpty == true &&
          !fields.containsKey('verifyemail')) {
        fields['verifyemail'] = verifyEmail!;
      }

      request.fields.addAll(fields);

      // IMAGE
      if (profilePictureBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'profilePicture',
            profilePictureBytes,
            filename: 'profilePicture.jpg',
            contentType: MediaType('image', 'jpeg'),
          ),
        );
      }

      // SEND
      final response = await ApiClient.instance.sendAndRead(request);

      if (response.statusCode == 200) {
        return response;
      } else {
        debugPrint("❌ Server error: ${response.statusCode}");
        debugPrint(response.body);
        showCustomSnackBar("❌", "Server error");
        return null;
      }
    } catch (e) {
      debugPrint("❌ Edit profile exception: $e");
      showCustomSnackBar("❌", "Something went wrong");
      return null;
    }
  }

  static Future<bool> savePayment({
    required String adsetId,
    required String userId,
    required String name,
    required String amount,
    required String paymentId,
    required String razorpayId,
    required Future<void> Function(String paymentId, String razorpayId)
        sendConfirmationEmail,
  }) async {
    try {
      final url = Uri.parse('https://srankbazaar.com/API/save_payment.php');
      final payload = {
        "adsetId": adsetId,
        "userId": userId,
        "name": name,
        "amount": amount,
        "payment_id": paymentId,
        "razorpay_id": razorpayId,
        "payment_done": 1,
        "created_at": DateTime.now().toIso8601String(),
        "updated_at": DateTime.now().toIso8601String(),
      };

      final response = await ApiClient.instance.post(
        url,
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(payload),
        timeout: const Duration(seconds: 25),
      );

      if (response.statusCode == 200) {
        await sendConfirmationEmail(paymentId, razorpayId);
        return true;
      } else {
        log('Failed to save payment. Status Code: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      log('Error saving payment: ${e.toString()}');
      return false;
    }
  }

  static Future<void> sendConfirmationEmail(
      String paymentId, String orderId) async {
    try {
      var url = Uri.parse(
          'https://srankbazaar.com/API/sendpaymentconformationandemail.php');
      // Prepare the data to send to the API
      Map<String, String> data = {
        "paymentId": paymentId,
        "orderId": orderId,
      };
      final response = await ApiClient.instance.post(
        url,
        body: data,
        timeout: ApiClient.defaultTimeout,
      );
      if (response.statusCode == 200) {
      } else {}
    } catch (e) {}
  }

  static Future<http.Response?> emailVerificationLink(
    id,
    email,
  ) async {
    try {
      final response = await ApiClient.instance.post(
          Uri.parse(
              'https://srankbazaar.com/api/email/verification-notification'),
          body: jsonEncode(<String, String>{
            "id": id,
            "email": email,
          }),
          headers: headers);
      if (response.statusCode == 200) {
        return response;
      } else {
        return response;
      }
    } catch (e) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> verifyEmailOtp({
    required String email,
    required String otp,
    required String message,
  }) async {
    final url = Uri.parse('https://srankbazaar.com/API/v1/email_verify.php');

    final headers = {
      'Content-Type': 'application/json',
      'Cookie': 'laravel_session=X4VBCB37r3DpdlpJA7Jf5ovmbi2NSz1E4Y3uYHkZ',
    };

    final body = json.encode({
      'email': email,
      'otp': otp,
      'message': message,
    });
    final request = http.Request('POST', url)
      ..headers.addAll(headers)
      ..body = body;

    try {
      final response = await ApiClient.instance.sendAndRead(
        request,
        timeout: ApiClient.defaultTimeout,
      );
      final responseBody = response.body;
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseBody,
        };
      } else {
        return {
          'success': false,
          'message': response.reasonPhrase ?? 'Unknown error',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  static Future<http.Response?> registerUser(name, email, number) async {
    try {
      final response = await ApiClient.instance.post(
          Uri.parse(ApiUrl.registerSendOtp),
          body: jsonEncode(<String, String>{
            "username": email,
            "mobile": number,
            "name": name,
          }),
          headers: headers);
      if (response.statusCode == 200) {
        return response;
      } else {
        return response;
      }
    } catch (e) {
      return null;
    }
  }

  static Future<http.Response?> verifyOtpRegister({
    required String mobile,
    required String otp,
  }) async {
    try {
      final uri = Uri.parse(ApiUrl.registerVerifyOtp);

      final response = await ApiClient.instance.post(
        uri,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "mobile": mobile,
          "otp": otp,
        }),
      );

      return response; // Always return Response
    } catch (e) {
      return null; // null = network/exception
    }
  }

  static Future<http.Response?> completeRegistration({
    required String name,
    required String mobile,
    required String email,
    required String signupAddress,
    String? referCode,
    required String deviceId,
  }) async {
    try {
      final uri = Uri.parse(ApiUrl.completeRegister);

      final response = await ApiClient.instance.post(
        uri,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "name": name,
          "mobile": mobile,
          "email": email,
          "signupAddress": signupAddress,
          "refer_code": referCode,
          "device_id": deviceId,
        }),
      );

      return response;
    } catch (e) {
      return null;
    }
  }

  static Future<http.Response?> applyConsultation({
    required String name,
    required String mobile,
    required String email,
    required String city,
    required String serviceType,
    required String businessType,
    String? message,
  }) async {
    try {
      final uri = Uri.parse(ApiUrl.applyConsultation);

      final response = await ApiClient.instance.post(
        uri,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "name": name,
          "mobile": mobile,
          "email": email,
          "city": city,
          "service_type": serviceType,
          "business_type": businessType,
          "message": message,
        }),
      );

      return response;
    } catch (e) {
      return null;
    }
  }

  static Future<http.StreamedResponse?> verifyOTPRegisterUser(String name,
      String email, String number, String address, String refer) async {
    var request =
        http.MultipartRequest('POST', Uri.parse('${serverURL}register.php'));
    request.fields['name'] = name;
    request.fields['email'] = email;
    request.fields['mobile'] = number;
    request.fields['signupAddress'] = address;
    request.fields['refer_code'] = refer;
    try {
      var response = await ApiClient.instance.send(
        request,
        timeout: ApiClient.defaultTimeout,
      );
      if (response.statusCode == 200) {
        return response;
      } else {
        return response;
      }
    } catch (e) {
      return null;
    }
  }

  // Number Login Api
  static Future<http.Response?> loginNum(number) async {
    try {
      final response = await ApiClient.instance.post(
          Uri.parse(ApiUrl.loginSendOtp),
          body: jsonEncode(<String, dynamic>{
            "username": number,
          }),
          headers: headers);
      if (response.statusCode == 200) {
        return response;
      } else {
        return response;
      }
    } catch (e) {
      return null;
    }
  }

  // Verify Otp Login
  static Future<http.Response?> verifyOTP(number, otp) async {
    (jsonEncode(<String, String>{
      "id": number,
      "otp": otp,
    }));
    try {
      final response = await ApiClient.instance.post(
          Uri.parse(ApiUrl.loginVerifyOtp),
          body: jsonEncode(<String, String>{
            "id": number,
            "otp": otp,
            "device_id": await getDeviceInfoString()
          }),
          headers: headers);
      if (response.statusCode == 200) {
        return response;
      } else {
        return response;
      }
    } catch (e) {
      return null;
    }
  }

  static Future<void> logout() async {
    try {
      final response = await ApiClient.instance.get(
        Uri.parse(ApiUrl.logout),
        headers: headers,
      );
      if (response.statusCode == 200) {
      } else {}
    } catch (e) {}
  }

// Otp Call
  static Future<List<Map<String, String>>?> numberOtp(
      String number, String otp) async {
    List<Map<String, String>> dataList = [];
    try {
      final response = await ApiClient.instance.get(
          Uri.parse(otpUrl(number: number, otp: otp)),
          headers: headers,
          timeout: ApiClient.externalTimeout);
      if (response.statusCode == 200) {
        dataList.add({"number": number.toString(), "otp": otp.toString()});
        return dataList;
      } else {
        return dataList;
      }
    } catch (e) {
      return null;
    }
  }

//   User details
  static Future<http.Response?> userDetails() async {
    try {
      final userId = UserRepository.getSUID();

      if (userId == null || userId.isEmpty) {
        debugPrint("❌ userDetails: User ID is null, skipping API call");
        return null;
      }

      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}details.php'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = jsonDecode(response.body);

        if (responseBody['status'] == true) {
          return response;
        } else {
          debugPrint("❌ API Error: ${response.body}");
          return null;
        }
      } else {
        debugPrint("❌ HTTP Error: ${response.statusCode}");
        return null; // ❗ no _handleResponse when ID is null or API failed
      }
    } catch (e) {
      debugPrint("❌ userDetails Exception: $e");
      return null;
    }
  }

// Offer Details
  static Future<List<Product>> fetchProducts() async {
    final Uri uri = Uri.parse('${serverURL}offerlist.php');

    final response = await ApiClient.instance.post(
      uri,
      headers: headers,
      body: jsonEncode(<String, dynamic>{
        'district': UserRepository.getDistrict(),
      }),
    );
    if (response.statusCode == 200) {
      return await parseJsonPayload(response.body, parseOfferProducts);
    } else {
      throw Exception('Failed to load products');
    }
  }

  static Future<http.Response?> defaultBanner() async {
    try {
      final response = await ApiClient.instance.get(
        Uri.parse('${serverURL}defaultSlider.php'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ApiClient.instance.logError('defaultBanner', e);
      return null;
    }
    return null;
  }

  static Future<http.Response?> allSkills() async {
    try {
      final response = await ApiClient.instance.get(
        Uri.parse('${serverURL}skills.json'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ApiClient.instance.logError('allSkills', e);
      return null;
    }
    return null;
  }

  static Future<http.Response?> purchaseBanner(
      String dist, String state) async {
    try {
      final response = await ApiClient.instance.post(
          Uri.parse('${serverURL}businessSlider.php'),
          headers: headers,
          body: jsonEncode({"district": dist, "state": state}));

      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ApiClient.instance.logError('purchaseBanner', e);
      return null;
    }
    return null;
  }

  static Future<http.Response?> districtWiseBannerPOST() async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}businessSlider.php'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ApiClient.instance.logError('districtWiseBannerPOST', e);
      return null;
    }
    return null;
  }

  static Future<http.Response?> getDistrict({required String pinCode}) async {
    final normalizedPin = pinCode.trim();
    if (normalizedPin.isEmpty) return null;

    final memoryCached = _pincodeMemoryCache[normalizedPin];
    if (memoryCached != null) {
      return memoryCached;
    }

    final dbCached = await DBHelper.getInstance.getApiCache(
      'pincode_$normalizedPin',
      maxAge: const Duration(hours: 24),
    );
    if (dbCached != null && dbCached.isNotEmpty) {
      final cachedResponse = http.Response(dbCached, 200);
      _pincodeMemoryCache[normalizedPin] = cachedResponse;
      return cachedResponse;
    }

    final inFlight = _pincodeInFlight[normalizedPin];
    if (inFlight != null) {
      return inFlight;
    }

    final future = () async {
      try {
        final response = await ApiClient.instance.get(
          Uri.parse('https://api.postalpincode.in/pincode/$normalizedPin'),
          headers: const {'Accept': 'application/json'},
          timeout: ApiClient.externalTimeout,
        );

        if (response.statusCode == 200) {
          _pincodeMemoryCache[normalizedPin] = response;
          await DBHelper.getInstance.saveApiCache(
            'pincode_$normalizedPin',
            response.body,
          );
          return response;
        }
        ApiClient.instance
            .logError('getDistrict', 'status=${response.statusCode}');
      } catch (e) {
        ApiClient.instance.logError('getDistrict', e);
      } finally {
        _pincodeInFlight.remove(normalizedPin);
      }
      return null;
    }();

    _pincodeInFlight[normalizedPin] = future;
    return future;
  }

  static Future<Map<String, String>?> getDistrictState(
      {required String pinCode}) async {
    try {
      final response = await getDistrict(pinCode: pinCode);
      if (response != null && response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        final Map<String, dynamic>? root = decoded is List && decoded.isNotEmpty
            ? (decoded.first is Map<String, dynamic>
                ? decoded.first as Map<String, dynamic>
                : null)
            : (decoded is Map<String, dynamic> ? decoded : null);

        final postOffices = root?['PostOffice'];
        if (postOffices is List && postOffices.isNotEmpty) {
          final firstOffice = postOffices.first;
          if (firstOffice is Map) {
            final district = firstOffice['District']?.toString() ?? '';
            final state = firstOffice['State']?.toString() ?? '';
            if (district.isNotEmpty || state.isNotEmpty) {
              return {
                'district': district,
                'state': state,
              };
            }
          }
        } else {
          debugPrint("No post offices found for this pinCode.");
        }
      }
    } catch (e) {
      ApiClient.instance.logError('getDistrictState', e);
    }

    return null; // In case of error or no data
  }

  static Future<http.Response?> category() async {
    try {
      final response = await ApiClient.instance.get(
        Uri.parse('${serverURL}categories.php'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ApiClient.instance.logError('category', e);
      return null;
    }
    return null;
  }

  static Future<http.Response?> professional() async {
    try {
      final response = await ApiClient.instance.get(
        Uri.parse('${serverURL}professionalskill.php'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ApiClient.instance.logError('professional', e);
      return null;
    }
    return null;
  }

  static Future<http.Response?> AllBusiness() async {
    try {
      final response = await ApiClient.instance.get(
        Uri.parse('${serverURL}v1/b_detail_hour.php'),
        headers: headers,
        timeout: const Duration(seconds: 25),
      );

      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ApiClient.instance.logError('AllBusiness', e);
      return null;
    }
    return null;
  }

  static Future<http.Response?> categoryWise() async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}categorywisebusiness.php'),
        headers: headers,
        body: jsonEncode(<String, String>{
          "id": "161",
        }),
      );

      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ApiClient.instance.logError('categoryWise', e);
      return null;
    }
    return null;
  }

  static Future<http.Response?> SearchByCategory(
      String latitude, String longitude) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}businessSlider.php'),
        headers: headers,
        body: jsonEncode(<String, String>{
          "id": "161",
        }),
      );

      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ApiClient.instance.logError('SearchByCategory', e);
      return null;
    }
    return null;
  }

  static Future<http.Response?> YoutubeVideo() async {
    try {
      final response = await ApiClient.instance.get(
        Uri.parse('${serverURL}get_videos.php'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ApiClient.instance.logError('YoutubeVideo', e);
      return null;
    }
    return null;
  }

  static Future<http.Response?> subCategoryPost({required String id}) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}categorywisebusiness.php'),
        body: jsonEncode(<String, dynamic>{"id": id}),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ApiClient.instance.logError('subCategoryPost', e);
      return null;
    }
    return null;
  }

  static Future<http.Response?> subCategory() async {
    try {
      final response = await ApiClient.instance.get(
        Uri.parse('${serverURL}v1/business_subcategory.php'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ApiClient.instance.logError('subCategory', e);
      return null;
    }
    return null;
  }

  static Future<http.Response?> digitslPopster(User? user) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}poster_categorie.php'),
        headers: headers,
        body: jsonEncode(<String, String>{
          "srank_id": user!.srankId,
        }),
      );

      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ApiClient.instance.logError('digitslPopster', e);
      return null;
    }
    return null;
  }

  static Future<PosterResponse?> fetchDigitalPosterList(
      User? user, String id) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}v1/poster.php'),
        headers: headers,
        body: jsonEncode({
          "id": id,
          "srank_id": user?.srankId,
        }),
      );
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        return PosterResponse.fromJson(jsonData);
      } else {
        return null;
      }
    } catch (e) {
      ApiClient.instance.logError('fetchDigitalPosterList', e);
      return null;
    }
  }

  static Future<http.Response?> categorywisebusinesslist(
      String id, Position? position) async {
    try {
      final lat = position?.latitude ?? AddressProvider.defaultLat;
      final long = position?.longitude ?? AddressProvider.defaultLng;
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}categorywisebusinesslist.php'),
        headers: headers,
        body: jsonEncode(
            <String, String>{"id": id, "lat": "$lat", "long": "$long"}),
      );

      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ApiClient.instance.logError('categorywisebusinesslist', e);
      return null;
    }
    return null;
  }

  static Future<BusinessTiming?> businessShowHour(String id) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}businesshours.php'),
        headers: headers,
        body: jsonEncode(<String, String>{
          "id": id,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        return BusinessTiming.fromJson(jsonData);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  static Future<List<BusinessImage>> businessShowImage(String id) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}businessImages.php'),
        headers: headers,
        body: jsonEncode({"id": id}),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => BusinessImage.fromJson(item)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  static Future<List<BusinessService>> businessViewService(String id) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}ViewService.php'),
        headers: headers,
        body: jsonEncode(<String, String>{
          "business_id": id,
        }),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => BusinessService.fromJson(item)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  static Future<List<BusinessProduct>> businessViewProduct(String id) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}ViewProduct.php'),
        headers: headers,
        body: jsonEncode(<String, String>{
          "business_id": id,
        }),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => BusinessProduct.fromJson(item)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  static Future<http.Response?> businessRating(String id) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}review_ratingCount.php'),
        headers: headers,
        body: jsonEncode(<String, String>{
          "business_id": id,
        }),
      );

      if (response.statusCode == 200) {
        return response;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  static Future<http.Response?> businessRatingMessage(String id) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}reviewlist.php'),
        headers: headers,
        body: jsonEncode(<String, String>{
          "business_id": id,
        }),
      );

      if (response.statusCode == 200) {
        return response;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  static Future<http.Response?> enquiryRaised(
      {required BusinessProfile list,
      required String desc,
      required BuildContext context}) async {
    final userProvider = context.read<UserProvider>().user;

    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}enquiryraised.php'),
        headers: headers,
        body: jsonEncode(<String, String>{
          "businessID": list.businessId!,
          "businessCategoryId": list.businessCategoryId!,
          "userid": list.userId!,
          "senderId": userProvider!.srankId,
          "businessmail": list.email!,
          "businessnumber": list.mobileNumber!,
          "businessName": list.businessName!,
          "businesscategoryName": list.businessCategoryName!,
          "enquiry": desc.toString()
        }),
      );
      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ApiClient.instance.logError('enquiryRaised', e);
      return null;
    }
    return null;
  }

  static Future<http.Response?> sendFeedback(
      {required String businessId,
      required String desc,
      required String rating,
      required BuildContext context,
      required User user}) async {
    Map<String, dynamic> feedbackData = {
      "business_id": businessId,
      "userid": user.srankId,
      "rating": rating,
      "review": desc,
      "username": user.name,
    };
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}addreview.php'),
        headers: headers,
        body: jsonEncode(feedbackData),
      );
      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ApiClient.instance.logError('sendFeedback', e);
      return null;
    }
    return null;
  }

  static Future<http.Response?> UpdateApp(
      {required BusinessProfile list,
      required String desc,
      required BuildContext context}) async {
    try {
      final response = await ApiClient.instance.get(
        Uri.parse(playStore),
        headers: headers,
        timeout: ApiClient.externalTimeout,
      );
      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ("Error making the request: $e");
      return null;
    }
    return null;
  }

  static Future<bool> isUpdateAvailable() async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      String currentVersion = packageInfo.version; // e.g., "1.2.3"
      final response = await ApiClient.instance.get(
        Uri.parse(playStore),
        timeout: ApiClient.externalTimeout,
      );
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        String latestVersion = jsonData['version'] ?? "0.0.0";
        double current = _versionToDouble(currentVersion);
        double latest = _versionToDouble(latestVersion);
        return latest > current;
      } else {
        debugPrint("Failed to fetch update info: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      debugPrint("Error checking for update: $e");
      return false;
    }
  }

  static double _versionToDouble(String version) {
    final parts = version.split('.');
    final major = parts.isNotEmpty ? parts[0] : '0';
    final minor = parts.length > 1 ? parts[1] : '0';
    final patch = parts.length > 2 ? parts[2] : '0';
    final combined = '$major.$minor$patch'; // "2.2.7" → "2.27"
    return double.tryParse(combined) ?? 0.0;
  }

  static Map<String, dynamic> _tryDecodeJsonMap(String body) {
    try {
      final parsed = jsonDecode(body);
      if (parsed is Map<String, dynamic>) {
        return parsed;
      }
    } catch (_) {}
    return <String, dynamic>{};
  }

  static String? _extractApiMessage(Map<String, dynamic> decoded) {
    final direct = decoded['message'] ?? decoded['error'];
    if (direct != null && direct.toString().trim().isNotEmpty) {
      return direct.toString().trim();
    }
    final errors = decoded['errors'];
    if (errors is Map) {
      for (final value in errors.values) {
        if (value is List && value.isNotEmpty) {
          return value.first.toString();
        }
        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString().trim();
        }
      }
    }
    return null;
  }

  static Future<BusinessDraftResponse> createBusinessDraft({
    required UpdateFlowProvider file,
    required Map<String, String> data,
    required AddressProvider addressProvider,
    required User user,
    String? overrideToken,
  }) async {
    try {
      final token = (overrideToken != null && overrideToken.isNotEmpty)
          ? overrideToken
          : accessToken;
      if (token == null || token.isEmpty) {
        return const BusinessDraftResponse(
          success: false,
          statusCode: 401,
          message: 'Session expired. Please login again.',
        );
      }

      if (file.brochureFile == null) {
        return const BusinessDraftResponse(
          success: false,
          statusCode: 400,
          message: 'Brochure PDF is required.',
        );
      }

      final brochure = File(file.brochureFile!.path);
      if (!await brochure.exists()) {
        return const BusinessDraftResponse(
          success: false,
          statusCode: 400,
          message: 'Selected brochure PDF file could not be read.',
        );
      }

      final sizeInBytes = await brochure.length();
      if (sizeInBytes > 10 * 1024 * 1024) {
        return const BusinessDraftResponse(
          success: false,
          statusCode: 400,
          message: 'Brochure PDF must be 10 MB or less.',
        );
      }

      if (file.logoImage != null) {
        final logoFile = File(file.logoImage!.path);
        if (await logoFile.exists()) {
          final logoSize = await logoFile.length();
          if (logoSize > 5 * 1024 * 1024) {
            return const BusinessDraftResponse(
              success: false,
              statusCode: 400,
              message: 'Logo image must be 5 MB or less.',
            );
          }
        }
      }

      final placemark = addressProvider.placemark;
      final gpsAddress = [
        placemark?.subLocality,
        placemark?.locality,
        placemark?.administrativeArea,
        placemark?.postalCode
      ].where((e) => e != null && e.isNotEmpty).map((e) => e!).join(', ');

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('https://srankbazaar.com/api/business-listing/draft'),
      );
      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      request.fields.addAll({
        if (file.draftToken != null && file.draftToken!.isNotEmpty)
          'draft_token': file.draftToken!,
        'businessName': data['businessName'] ?? '',
        'email': data['email'] ?? '',
        'pincode': data['pinCode'] ?? '',
        'mobileNumber': data['phone'] ?? '',
        'whatsappNumber': data['whatApps'] ?? '',
        'contactpersonname': data['personName'] ?? '',
        'fullAddress': data['address'] ?? '',
        'Description': data['description'] ?? '',
        'businessCategoryId': data['isSelectCategoryId'] ?? '',
        'businessCategoryName': data['isSelectCategoryName'] ?? '',
        'userId': user.srankId,
        'business_type': data['businessType'] ?? '',
        'businesssubCategoryId': data['isSelectSubCategoryId'] ?? '',
        'businessSubCategoryName': data['isSelectSubCategoryName'] ?? '',
        'email_verified': data['email_verified'] ?? '0',
        'tagLine': data['tagLine'] ?? '',
        'website': data['website'] ?? '',
        'deviceId': getCurrentPlatform(),
        'yearofeastablished': data['establish'] ?? '',
        'gpslatitude': '${addressProvider.latitude}',
        'gpslongitude': '${addressProvider.longitude}',
        'gpsaddress': gpsAddress,
        'modePayment': data['payments'] ?? '',
        'area': data['area'] ?? '',
        'city': data['city'] ?? '',
        'state': data['state'] ?? '',
      });

      request.files.add(
        await http.MultipartFile.fromPath(
          'brouchre',
          brochure.path,
          contentType: MediaType('application', 'pdf'),
        ),
      );

      if (file.logoImage != null && File(file.logoImage!.path).existsSync()) {
        request.files.add(
          await http.MultipartFile.fromPath('logo', file.logoImage!.path),
        );
      }

      final httpResponse = await ApiClient.instance.sendAndRead(
        request,
        timeout: const Duration(seconds: 45),
      );
      debugPrint(
          'createBusinessDraft status=${httpResponse.statusCode}');

      final decoded = _tryDecodeJsonMap(httpResponse.body);
      final message = _extractApiMessage(decoded);

      if (httpResponse.statusCode == 401) {
        return BusinessDraftResponse(
          success: false,
          statusCode: 401,
          message: message ?? 'Session expired. Please login again.',
        );
      }

      final statusVal = decoded['status']?.toString().toLowerCase();
      final successField = decoded['success'];
      final hasError = decoded['error'] != null ||
          (successField is bool && !successField);
      final draftToken =
          (decoded['Draft_token'] ?? decoded['draft_token'])?.toString();
      final businessId =
          (decoded['Business_id'] ?? decoded['business_id'])?.toString();

      final isSuccess = httpResponse.statusCode == 200 &&
          !hasError &&
          (statusVal == 'success' ||
              statusVal == 'true' ||
              successField == true) &&
          draftToken != null &&
          draftToken.isNotEmpty;

      return BusinessDraftResponse(
        success: isSuccess,
        statusCode: httpResponse.statusCode,
        draftToken: draftToken,
        businessId: businessId,
        message: message,
      );
    } catch (e) {
      debugPrint('createBusinessDraft error: $e');
      return BusinessDraftResponse(
        success: false,
        statusCode: 0,
        message: 'Failed to save business draft: $e',
      );
    }
  }

  static Future<BusinessPaymentOrderResponse> createBusinessPaymentOrder({
    required String draftToken,
    String? overrideToken,
  }) async {
    try {
      final token = (overrideToken != null && overrideToken.isNotEmpty)
          ? overrideToken
          : accessToken;
      if (token == null || token.isEmpty) {
        return const BusinessPaymentOrderResponse(
          success: false,
          statusCode: 401,
          message: 'Session expired. Please login again.',
        );
      }

      final response = await ApiClient.instance.post(
        Uri.parse('https://srankbazaar.com/api/business-listing/payment/order'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: {'draft_token': draftToken},
        timeout: const Duration(seconds: 25),
      );

      debugPrint(
          'createBusinessPaymentOrder status=${response.statusCode}');

      final decoded = _tryDecodeJsonMap(response.body);
      final message = _extractApiMessage(decoded);

      if (response.statusCode == 401) {
        return BusinessPaymentOrderResponse(
          success: false,
          statusCode: 401,
          message: message ?? 'Session expired. Please login again.',
        );
      }

      final statusVal = decoded['status']?.toString().toLowerCase();
      final successField = decoded['success'];
      final hasError = decoded['error'] != null ||
          (successField is bool && !successField);
      final key = decoded['key']?.toString();
      final orderId = decoded['order_id']?.toString();
      final amountRaw = decoded['amount'];
      final amount = amountRaw is int
          ? amountRaw
          : int.tryParse(amountRaw?.toString() ?? '');
      final currency = (decoded['currency']?.toString().isNotEmpty ?? false)
          ? decoded['currency'].toString()
          : 'INR';
      final businessId =
          (decoded['business_id'] ?? decoded['Business_id'])?.toString();

      final isSuccess = response.statusCode == 200 &&
          !hasError &&
          (statusVal == 'success' ||
              statusVal == 'true' ||
              successField == true) &&
          key != null &&
          key.isNotEmpty &&
          orderId != null &&
          orderId.isNotEmpty &&
          amount != null &&
          amount > 0;

      return BusinessPaymentOrderResponse(
        success: isSuccess,
        statusCode: response.statusCode,
        key: key,
        orderId: orderId,
        amount: amount,
        currency: currency,
        businessId: businessId,
        message: message,
      );
    } catch (e) {
      debugPrint('createBusinessPaymentOrder error: $e');
      return BusinessPaymentOrderResponse(
        success: false,
        statusCode: 0,
        message: 'Failed to create payment order: $e',
      );
    }
  }

  static Future<BusinessPaymentVerifyResponse> verifyBusinessListingPayment({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
    String? overrideToken,
  }) async {
    try {
      final token = (overrideToken != null && overrideToken.isNotEmpty)
          ? overrideToken
          : accessToken;
      if (token == null || token.isEmpty) {
        return const BusinessPaymentVerifyResponse(
          success: false,
          statusCode: 401,
          message: 'Session expired. Please login again.',
        );
      }

      if (razorpayOrderId.trim().isEmpty ||
          razorpayPaymentId.trim().isEmpty ||
          razorpaySignature.trim().isEmpty) {
        return const BusinessPaymentVerifyResponse(
          success: false,
          statusCode: 400,
          message: 'Missing payment verification details.',
        );
      }

      debugPrint(
        'verifyBusinessListingPayment tokenLen=${token.length} orderId=$razorpayOrderId paymentId=$razorpayPaymentId',
      );

      final response = await ApiClient.instance.post(
        Uri.parse(
            'https://srankbazaar.com/api/business-listing/payment/verify'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: {
          'razorpay_order_id': razorpayOrderId,
          'razorpay_payment_id': razorpayPaymentId,
          'razorpay_signature': razorpaySignature,
        },
        timeout: const Duration(seconds: 25),
      );

      debugPrint(
          'verifyBusinessListingPayment status=${response.statusCode}');

      final decoded = _tryDecodeJsonMap(response.body);
      final message = _extractApiMessage(decoded);

      if (response.statusCode == 401) {
        return BusinessPaymentVerifyResponse(
          success: false,
          statusCode: 401,
          message: message ?? 'Session expired. Please login again.',
        );
      }

      final statusVal = decoded['status']?.toString().toLowerCase();
      final successField = decoded['success'];
      final alreadyVerified =
          message?.toLowerCase().contains('already verified') ?? false;
      final hasError = decoded['error'] != null ||
          (successField is bool && !successField);
      final isSuccess = alreadyVerified ||
          (response.statusCode == 200 &&
              (!hasError &&
                  (statusVal == 'success' ||
                      statusVal == 'already_verified' ||
                      statusVal == 'verified' ||
                      statusVal == 'ok' ||
                      statusVal == 'true' ||
                      statusVal == '1' ||
                      successField == true ||
                      decoded['verified'] == true ||
                      response.body.trim().toLowerCase() == 'success')));

      return BusinessPaymentVerifyResponse(
        success: isSuccess,
        statusCode: response.statusCode,
        message: message,
        businessId:
            (decoded['business_id'] ?? decoded['Business_id'])?.toString(),
      );
    } catch (e) {
      debugPrint('verifyBusinessListingPayment error: $e');
      return BusinessPaymentVerifyResponse(
        success: false,
        statusCode: 0,
        message: 'Failed to verify payment: $e',
      );
    }
  }

  static Future<void> recordBusinessPaymentFailure({
    required String orderId,
    String? failureReason,
    String? overrideToken,
  }) async {
    try {
      final token = (overrideToken != null && overrideToken.isNotEmpty)
          ? overrideToken
          : accessToken;
      if (token == null || token.isEmpty) return;

      final response = await ApiClient.instance.post(
        Uri.parse(
            'https://srankbazaar.com/api/business-listing/payment/failed'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: {
          'order_id': orderId,
          if (failureReason != null && failureReason.trim().isNotEmpty)
            'failure_reason': failureReason.trim(),
        },
        timeout: const Duration(seconds: 15),
      );

      debugPrint(
          'recordBusinessPaymentFailure status=${response.statusCode}');
    } catch (e) {
      debugPrint('recordBusinessPaymentFailure error: $e');
    }
  }

  static Future<http.Response?> addBusinessList(
      UpdateFlowProvider file,
      String id,
      Map<String, String> data,
      AddressProvider addressProvider,
      User user) async {
    final placemark = addressProvider.placemark;
    final address = [
      placemark?.subLocality,
      placemark?.locality,
      placemark?.administrativeArea,
      placemark?.postalCode
    ].where((e) => e != null && e.isNotEmpty).map((e) => e!).join(', ');
    try {
      var request = http.MultipartRequest(
          'POST', Uri.parse('${serverURL}addBusiness.php'));
      request.headers.addAll(headers);
      request.fields.addAll({
        "userId": user.srankId,
        "businessId": id, // This seems to be a placeholder
        "business_type": data['businessType'] ?? '',
        "businessCategoryId": data['isSelectCategoryId'] ?? '',
        "businessCategoryName": data['isSelectCategoryName'] ?? '',
        "businesssubCategoryId": data['isSelectSubCategoryId'] ?? '',
        "businessSubCategoryName": data['isSelectSubCategoryName'] ?? '',
        "businessName": data['businessName'] ?? '',
        "email": data['email'] ?? '',
        "email_verified": data['email_verified'] ?? '0',
        "pincode": data['pinCode'] ?? '',
        "mobileNumber": data['phone'] ?? '',
        "contactpersonname": data['personName'] ?? '',
        "whatsappNumber": data['whatApps'] ?? '',
        "fullAddress": data['address'] ?? '',
        "tagLine": data['tagLine'] ?? '',
        "Description": data['description'] ?? '',
        "website": data['website'] ?? '',
        "deviceId": getCurrentPlatform(),
        "yearofeastablished": data['establish'] ?? '',
        "gpslatitude": data['gpslatitude'] ?? "${addressProvider.latitude}",
        "gpslongitude": data['gpslongitude'] ?? "${addressProvider.longitude}",
        "gpsaddress": address,
        "modePayment": data['payments'] ?? '',
        "area": data['area'] ?? '',
        "city": data['city'] ?? '',
        "state": data['state'] ?? '',
      });
      if (file.logoImage != null) {
        request.files.add(
            await http.MultipartFile.fromPath('logo', file.logoImage!.path));
      }

      if (file.brochureFile != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'brouchre',
          file.brochureFile!.path,
          contentType: MediaType('application', 'pdf'),
        ));
      }

      final httpResponse = await ApiClient.instance.sendAndRead(request);
      debugPrint(
          'addBusiness status=${httpResponse.statusCode} body=${httpResponse.body}');

      if (httpResponse.statusCode == 200) {
        invalidateBusinessCompletionCache(id);
        return httpResponse;
      } else {
        await _handleResponse(httpResponse);
      }
    } catch (e) {
      debugPrint('addBusiness error: $e');
    }
    return null;
  }

  static Future<http.Response?> addBusinessTime(
      Map<String, String> body) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}add24Hours.php'),
        headers: headers,
        body: jsonEncode(body),
      );
      if (response.statusCode == 200) {
        invalidateBusinessCompletionCache(body['business_id']);
        return response;
      }
      throw Exception('Failed: ${response.statusCode}');
    } catch (e) {
      debugPrint('Error making request: $e');
      return null;
    }
  }

  static Future<http.Response?> addBusinessImageUpload(
      UpdateFlowProvider file) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${serverURL}insertbusinessbanner.php'),
      );

      request.fields['business_id'] = file.businessId!;

      for (var image in file.selectedImages) {
        File imageFile = File(image.path);
        if (await imageFile.exists()) {
          request.files.add(await http.MultipartFile.fromPath(
            'upload[]',
            imageFile.path,
            contentType: MediaType('image', 'jpeg'),
          ));
        }
      }

      final httpResponse = await ApiClient.instance.sendAndRead(request);

      if (httpResponse.statusCode == 200) {
        invalidateBusinessCompletionCache(file.businessId);
        return httpResponse;
      }
    } catch (e) {
      ApiClient.instance.logError('addBusinessImageUpload', e);
    }
    return null;
  }

  static Future<http.Response?> addBusinessServices(
      UpdateFlowProvider file) async {
    try {
      final pending = file.selectedServices
          .where((item) => _uploadedBatchItem[item] != true)
          .toList();
      if (pending.isEmpty) {
        return http.Response('{"status":true}', 200);
      }

      http.Response? lastResponse;
      const int batchSize = 3;
      for (int i = 0; i < pending.length; i += batchSize) {
        final chunk = pending.sublist(
          i,
          (i + batchSize < pending.length) ? i + batchSize : pending.length,
        );
        final responses = await Future.wait<http.Response?>(
          chunk.map((item) async {
            final request = http.MultipartRequest(
              'POST',
              Uri.parse('${serverURL}AddBusinessService.php'),
            );
            request.fields.addAll({
              "businessId": file.businessId ?? "",
              "serviceName": item['name']?.toString() ?? "",
              "service_price": item['fee']?.toString() ?? "",
            });

            final response = await ApiClient.instance.sendAndRead(request);
            if (response.statusCode == 200) {
              _uploadedBatchItem[item] = true;
            }
            return response;
          }),
        );

        for (final response in responses) {
          if (response == null || response.statusCode != 200) {
            return response;
          }
          lastResponse = response;
        }
      }
      invalidateBusinessCompletionCache(file.businessId);
      return lastResponse;
    } catch (e) {
      ApiClient.instance.logError('addBusinessServices', e);
    }
    return null;
  }

  static Future<bool> editBusinessService({
    required String serviceId,
    required String serviceName,
    required String servicePrice,
  }) async {
    try {
      final uri = Uri.parse('${serverURL}EditBusinessService.php');

      final request = http.MultipartRequest('POST', uri);

      // ✅ form-data fields
      request.fields['_token'] = 'ikgxWCmoLNi1V0o9MfOTx93OqVtU0WnYbftd8SXm';
      request.fields['serviceID'] = serviceId;
      request.fields['serviceName'] = serviceName;
      request.fields['service_price'] = servicePrice;

      // ✅ send request
      final response = await ApiClient.instance.sendAndRead(request);

      if (response.statusCode == 200) {
        debugPrint('Response: ${response.body}');
        final data = json.decode(response.body);

        // 🔁 adjust according to API response
        if (data['status'] == "200" || data['message'] == 'updated') {
          return true;
        } else {
          return false;
        }
      } else {
        debugPrint('HTTP Error: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      debugPrint('Edit Service Error: $e');
      return false;
    }
  }

  static Future<bool> deleteService(String serviceId) async {
    const String url = '${serverURL}DeleteService.php';

    try {
      final response = await ApiClient.instance.delete(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode({'serviceID': serviceId}),
      );

      if (response.statusCode == 200) {
        final data = response.body.toString();

        // ✅ Agar response me "Delete Successfully" hai
        if (data.contains("Delete Successfully")) {
          return true;
        } else {
          return false;
        }
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  static Future<http.Response?> addBusinessProduct(
      UpdateFlowProvider file) async {
    try {
      final pending = file.products
          .where((item) => _uploadedBatchItem[item] != true)
          .toList();
      if (pending.isEmpty) {
        return http.Response('{"status":true}', 200);
      }

      http.Response? lastResponse;
      const int batchSize = 2;
      for (int i = 0; i < pending.length; i += batchSize) {
        final chunk = pending.sublist(
          i,
          (i + batchSize < pending.length) ? i + batchSize : pending.length,
        );
        final responses = await Future.wait<http.Response?>(
          chunk.map((product) async {
            final request = http.MultipartRequest(
              'POST',
              Uri.parse('${serverURL}addproduct.php'),
            );

            final String name = product['name']?.toString() ?? '';
            final String desc = product['description']?.toString() ?? '';
            final String mrp = product['price']?.toString() ?? '0';
            final String discount = product['discount']?.toString() ?? '0';
            final String imagePath = product['image']?.toString() ?? '';

            request.fields.addAll({
              "businessId": file.businessId ?? "",
              "productName": name,
              "productDesc": desc,
              "productMrp": mrp,
              "productDiscount": discount,
              "productDprice": discountPrice(mrp, discount),
              "productQuantity": "2", // Static quantity
            });

            if (imagePath.isNotEmpty && await File(imagePath).exists()) {
              request.files.add(
                  await http.MultipartFile.fromPath('productImage', imagePath));
            }

            final response = await ApiClient.instance.sendAndRead(request);
            if (response.statusCode == 200) {
              _uploadedBatchItem[product] = true;
            }
            return response;
          }),
        );

        for (final response in responses) {
          if (response == null || response.statusCode != 200) {
            return response;
          }
          lastResponse = response;
        }
      }
      invalidateBusinessCompletionCache(file.businessId);
      return lastResponse;
    } catch (e) {
      ApiClient.instance.logError('addBusinessProduct', e);
      return null;
    }
  }

  static Future<bool> editBusinessProduct({
    required String productId,
    required String productName,
    required String productDesc,
    required double productMrp,
    required double productDiscount,
    required double productDprice,
    required int productQuantity,
    File? productImage,
    required int imageUpdate, // 1 if image updated, 0 if not
  }) async {
    try {
      final uri = Uri.parse("https://srankbazaar.com/API/EditProduct.php");

      var request = http.MultipartRequest('POST', uri);

      // Fields
      request.fields['_token'] = '_ikgxWCmoLNi1V0o9MfOTx93OqVtU0WnYbftd8SXm';
      request.fields['productID'] = productId;
      request.fields['productName'] = productName;
      request.fields['productDesc'] = productDesc;
      request.fields['productMrp'] = productMrp.toString();
      request.fields['productDiscount'] = productDiscount.toString();
      request.fields['productDprice'] = productDprice.toString();
      request.fields['productQuantity'] = productQuantity.toString();
      request.fields['imageUpdate'] = imageUpdate.toString();

      // Optional image upload
      if (productImage != null && imageUpdate == 1) {
        request.files.add(await http.MultipartFile.fromPath(
          'productImage',
          productImage.path,
          contentType: MediaType('image', 'jpeg'), // or png based on file
        ));
      }

      // Send request
      final response = await ApiClient.instance.sendAndRead(request);
      final respStr = response.body;

      if (response.statusCode == 200) {
        final jsonResp = jsonDecode(respStr);
        if (jsonResp['status'] == "200") {
          return true; // Success
        } else {
          return false;
        }
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  static Future<bool> deleteProduct(String productId) async {
    const String url = '${serverURL}DeleteProduct.php';

    try {
      final response = await ApiClient.instance.delete(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode({'product_id': productId}),
      );

      if (response.statusCode == 200) {
        final data = response.body.toString();

        // ✅ Agar response me "Delete Successfully" hai
        if (data.contains("Delete Successfully")) {
          return true;
        } else {
          return false;
        }
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  static String discountPrice(String mrp, String dis) {
    try {
      double price = double.parse(mrp);
      double discount = double.parse(dis);
      double discountedPrice = price - (price * discount / 100);
      return discountedPrice.toStringAsFixed(2);
    } catch (e) {
      return "0.00";
    }
  }

  static Future<http.Response?> businessModel(String id) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}mybusinesslist.php'),
        headers: headers,
        body: jsonEncode(<String, dynamic>{"id": id}),
      );

      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ("Error making the request: $e");
      return null;
    }
    return null;
  }

//   -------------------HRMS Backend Api------------------------

  static Future<http.Response?> hrmsUserCreate({
    required String srankId,
    required String fullName,
    required String email,
    required String phoneNo,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}v1/addjobseekerprofile.php'),
        headers: headers,
        body: jsonEncode({
          "srank_id": srankId,
          "full_name": fullName,
          "email": email,
          "phone_no": phoneNo,
        }),
      );

      if (response.statusCode == 200) {
        return response;
      } else {}
    } catch (e) {}
    return null;
  }

  static Future<http.Response?> hrmsUserDetails(String srankId) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}v1/job_user.php'),
        headers: headers,
        body: jsonEncode(<String, String>{
          "srank_id": srankId,
        }),
      );
      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ("Error making the request: $e");
      return null;
    }
    return null;
  }

  // static Future<http.StreamedResponse?> hrmsUserDetailsUpdate({
  //   required JobSeekerProfile jobSeekerProfile,
  //   String? cvFilePath,
  //   String? profilePicturePath,
  // }) async {
  //   try {
  //     var request = http.MultipartRequest(
  //       'POST',
  //       Uri.parse('https://srankbazaar.com/API/updatejobseekerprofile.php'),
  //     );
  //
  //     // Convert model to map
  //     final Map<String, dynamic> profileMap = jobSeekerProfile.toJson();
  //
  //     // Remove null or empty values
  //     profileMap.removeWhere(
  //         (key, value) => value == null || value.toString().trim().isEmpty);
  //
  //     // Convert all to String
  //     profileMap.forEach((key, value) {
  //       request.fields[key] = value.toString();
  //     });
  //
  //     // Handle CV file
  //     if (cvFilePath != null &&
  //         cvFilePath.isNotEmpty &&
  //         !cvFilePath.startsWith('http')) {
  //       request.files.add(
  //         await http.MultipartFile.fromPath('resume_file', cvFilePath),
  //       );
  //     }
  //
  //     // Handle profile picture
  //     if (profilePicturePath != null &&
  //         profilePicturePath.isNotEmpty &&
  //         !profilePicturePath.startsWith('http')) {
  //       request.files.add(
  //         await http.MultipartFile.fromPath(
  //             'profile_picture', profilePicturePath),
  //       );
  //     }
  //
  //     // Send request
  //     final http.StreamedResponse response = await request.send();
  //
  //     if (response.statusCode == 200) {
  //       return response;
  //     } else {
  //       print("Failed: ${response.statusCode}");
  //       return response;
  //     }
  //   } catch (e) {
  //     print("Error during request: $e");
  //     return null;
  //   }
  // }
  //

  static Future<http.StreamedResponse?> hrmsUserDetailsUpdate({
    required JobSeekerProfile jobSeekerProfile,
    String? cvFilePath,
    String? profilePicturePath,
  }) async {
    try {
      final uri = Uri.parse('${serverURL}updatejobseekerprofile.php');
      final request = http.MultipartRequest('POST', uri);

      final Map<String, dynamic> profileMap = jobSeekerProfile.toJson();

      profileMap.removeWhere(
        (key, value) => value == null || value.toString().trim().isEmpty,
      );

      profileMap.forEach((key, value) {
        request.fields[key] = value.toString();
      });

      if (cvFilePath != null &&
          cvFilePath.isNotEmpty &&
          !cvFilePath.startsWith('http')) {
        final cvFile = File(cvFilePath);
        if (await cvFile.exists()) {
          request.files.add(
            await http.MultipartFile.fromPath('resume', cvFilePath),
          );
        } else {}
      }

      if (profilePicturePath != null &&
          profilePicturePath.isNotEmpty &&
          !profilePicturePath.startsWith('http')) {
        final profilePicFile = File(profilePicturePath);
        if (await profilePicFile.exists()) {
          request.files.add(
            await http.MultipartFile.fromPath(
                'profile_picture', profilePicturePath),
          );
        } else {}
      }

      final response = await ApiClient.instance.send(request);

      if (response.statusCode == 200) {
      } else {}

      return response;
    } catch (e) {
      return null;
    }
  }

  static Future<http.Response?> JobSeeeker(String srankId) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}fetchjobs.php'),
        headers: headers,
        body: jsonEncode(<String, String>{"srank_id": srankId, "district": ""}),
      );
      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ("Error making the request: $e");
      return null;
    }
    return null;
  }

  // Apply Job APi
  static Future<http.Response?> jobApply(String srankId, String jobid) async {
    final Map<String, dynamic> requestBody = {
      'jobid': jobid,
      'srank_id': srankId,
    };

    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}jobapplication.php'),
        headers: headers,
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ("Error making the request: $e");
      return null;
    }
    return null;
  }

  // Job Hiriring
  static Future<http.Response?> jobAdd(JobModelHire job) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}addjob.php'),
        headers: headers,
        body: jsonEncode(job.toJson()),
      );
      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ("Error making the request: $e");
      return null;
    }
    return null;
  }

  static Future<http.Response?> jobEdit(JobModelHire job) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}editjob.php'),
        headers: headers,
        body: jsonEncode(job.toJson()),
      );
      if (response.statusCode == 200) {
        return response;
      } else {}
    } catch (e) {}

    return null;
  }

  static Future<List<JobApplicationModel>> jobHiringJobApplied({
    required String srank_id,
    required int jobId,
  }) async {
    try {
      final uri = Uri.parse('${serverURL}myjobs.php');

      final body = json.encode({
        "srank_id": srank_id,
        "job_id": jobId,
      });
      final response = await ApiClient.instance.post(
        uri,
        headers: headers,
        body: body,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        if (responseData['status'] == true &&
            responseData['jobapplications'] is List) {
          final List jobList = responseData['jobapplications'];

          return jobList
              .map((app) => JobApplicationModel.fromJson(app))
              .toList();
        } else {}
      } else {}
    } catch (e) {}

    return []; // Safe fallback
  }

  static Future<http.Response?> shortlistCandidate(
      String jobId, String jobseekerSrankId) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}shortlistedprofile.php'),
        headers: headers,
        body: json.encode({
          "srank_id": UserRepository.getSUID(),
          "job_id": jobId,
          "jobseeker_srank_id": jobseekerSrankId,
        }),
      );
      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ("Error making the request: $e");
      return null;
    }
    return null;
  }

  static Future<http.Response?> rejectCandidate(
      String jobId, String jobseekerSrankId) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}rejectedprofile.php'),
        headers: headers,
        body: json.encode({
          "srank_id": UserRepository.getSUID(),
          "job_id": jobId,
          "jobseeker_srank_id": jobseekerSrankId,
        }),
      );
      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ("Error making the request: $e");
      return null;
    }
    return null;
  }

  static Future<http.Response?> adSetPrice() async {
    try {
      final response = await ApiClient.instance.get(
        Uri.parse('${serverURL}adsetprice.php'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ("Error making the request: $e");
      return null;
    }
    return null;
  }

  static Future<http.Response?> uploadAdsetWithImage(
      AdsetUploadModel model) async {
    const String url = '${serverURL}adset.php';

    try {
      var request = http.MultipartRequest('POST', Uri.parse(url));

      // Attach image file if available
      if (model.imagePath != null && model.imagePath!.isNotEmpty) {
        File imageFile = File(model.imagePath!);
        if (await imageFile.exists()) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'upload',
              imageFile.path,
              filename: basename(imageFile.path),
            ),
          );
        } else {
          return null;
        }
      }

      // Add form fields from the model
      request.fields.addAll(model.toMap());

      // Send the multipart request
      var response = await ApiClient.instance.sendAndRead(request);

      if (response.statusCode == 200) {
        return response;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  static Future<http.Response?> adsetHistoryPage() async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}fetch_adset.php'),
        headers: headers,
        body: json.encode({"id": UserRepository.getSUID()}),
      );
      return response;
    } catch (e) {
      return null;
    }
  }

  static Future<http.Response?> support(
      User user, String busines, String title, String msg) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}feedback.php'),
        headers: headers,
        body: jsonEncode(<String, String>{
          "email": user.email,
          "name": user.name,
          "number": user.mobile,
          "user": user.srankId,
          "business_type": title,
          "feedback": title,
          "message": msg
        }),
      );
      return response;
    } catch (e) {
      return null;
    }
  }

  static Future<http.Response?> jobCategory() async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}job_categories_api.php'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        return response;
      } else {
        ("Failed to load user data: ${response.statusCode}");
      }
    } catch (e) {
      ("Error making the request: $e");
      return null;
    }
    return null;
  }

  // job List
  static Future<http.Response?> jobAddList() async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}jobapplicationsstatus.php'),
        headers: headers,
        body: json.encode({"srank_id": UserRepository.getSUID()}),
      );
      return response;
    } catch (e) {
      return null;
    }
  }

  static Future<http.Response?> chatList() async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}chatuser_list.php'),
        headers: headers,
        body: json.encode({"srank_id": UserRepository.getSUID()}),
      );
      return response;
    } catch (e) {
      return null;
    }
  }

  static Future<http.Response?> chatMessageApi(
      String senderId, String reciverId, String businessId) async {
    Map<String, dynamic> data = {
      "sender_id": senderId,
      "receiver_id": reciverId,
      "business_id": businessId
    };
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}chatting.php'),
        headers: headers,
        body: jsonEncode(data),
      );
      return response;
    } catch (e) {
      return null;
    }
  }

  static Future<http.Response?> chatSendMessage(
      ChatMessageModel chatMessageModel) async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}chatInsert.php'),
        headers: headers,
        body: jsonEncode(chatMessageModel.toJson()),
      );
      return response;
    } catch (e) {
      return null;
    }
  }

  static Future<http.Response?> NotificationPublic() async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}allnotification.php'),
        headers: headers,
        body: json.encode({"srank_id": UserRepository.getSUID()}),
      );
      return response;
    } catch (e) {
      return null;
    }
  }

  static Future<http.Response?> NotificationPrivate() async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}get_notification.php'),
        headers: headers,
        body: json.encode({"srank_id": UserRepository.getSUID()}),
      );
      return response;
    } catch (e) {
      return null;
    }
  }

  static Future<http.Response?> NotificationEnquiry() async {
    try {
      final response = await ApiClient.instance.post(
        Uri.parse('${serverURL}enquiryList.php'),
        headers: headers,
        body: json.encode({"id": UserRepository.getSUID()}),
      );
      return response;
    } catch (e) {
      return null;
    }
  }

  static Future<String?> SrankAi(String question) async {
    try {
      final response = await ApiClient.instance.get(
        Uri.parse('http://192.168.113.83:5000/ask?prompt=$question'),
        headers: headers,
        timeout: ApiClient.externalTimeout,
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['res']; // Assuming API returns {"res": "your text"}
      } else {
        return 'Error: ${response.statusCode}';
      }
    } catch (e) {
      return 'Exception: $e';
    }
  }
}

class UpdateProvider with ChangeNotifier {
  bool _isUpdateAvailable = false;
  bool get isUpdateAvailable => _isUpdateAvailable;

  String currentVersion = '';
  String get version => currentVersion;

  Future<void> checkForUpdate(String playStoreUrl, String iosUrl) async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      currentVersion = Platform.isIOS ? "3.2" : packageInfo.version;

      if (Platform.isAndroid) {
        final responseAndroid = await ApiClient.instance.get(
          Uri.parse(playStoreUrl),
          timeout: ApiClient.externalTimeout,
        );
        if (responseAndroid.statusCode == 200) {
          final jsonData = json.decode(responseAndroid.body);
          String latestVersion = jsonData['version'] ?? "0.0.0";
          double current = _versionToDouble(currentVersion);
          double latest = _versionToDouble(latestVersion);
          _isUpdateAvailable = latest > current;
        }
      } else if (Platform.isIOS) {
        final responseIos = await ApiClient.instance.get(
          Uri.parse(iosUrl),
          timeout: ApiClient.externalTimeout,
        );
        if (responseIos.statusCode == 200) {
          final jsonData = json.decode(responseIos.body);
          if (jsonData["resultCount"] > 0) {
            String latestVersion = jsonData["results"][0]["version"] ?? "0.0.0";
            List<int> latestParts = latestVersion
                .split('.')
                .map((e) => int.tryParse(e) ?? 0)
                .toList();
            List<int> currentParts = currentVersion
                .split('.')
                .map((e) => int.tryParse(e) ?? 0)
                .toList();
            int latestMajor = latestParts.isNotEmpty ? latestParts[0] : 0;
            int currentMajor = currentParts.isNotEmpty ? currentParts[0] : 0;
            _isUpdateAvailable = latestMajor > currentMajor;
          }
        }
      }

      notifyListeners();
    } catch (e) {
      debugPrint("Error checking for update: $e");
    }
  }

  double _versionToDouble(String version) {
    final parts = version.split('.');
    final major = parts.isNotEmpty ? parts[0] : '0';
    final minor = parts.length > 1 ? parts[1] : '0';
    final patch = parts.length > 2 ? parts[2] : '0';
    final combined = '$major.$minor$patch';
    return double.tryParse(combined) ?? 0.0;
  }
}
