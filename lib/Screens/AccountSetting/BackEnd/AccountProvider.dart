import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:srankbazaar/Model/Dynamic/BusinessModel.dart';
import 'package:srankbazaar/Model/Dynamic/User.dart'; // Ensure this is the correct path for your User model
import 'dart:convert';
import 'package:srankbazaar/SrankBazaar.dart';
import 'package:srankbazaar/bittudev.dart';
import '../../../Chat/Model/chatModel.dart';
import '../../../CustomFunction.dart';
import '../../../Database/DBHelper.dart';
import '../../../HRMS/Backend/Model/JobSeeker.dart';
import '../../../HRMS/Backend/Model/JobSeekerProfile.dart';
import '../../../Model/Dynamic/BusinessProfile.dart';
import '../../../Model/Dynamic/Category.dart';
import '../../../Model/Dynamic/DefaultBanner.dart';
import '../../../Model/Dynamic/DigitalPosterModel.dart';
import '../../../Model/Dynamic/YoutubeVideo.dart';

class UserProvider with ChangeNotifier {
  List<String> _allSkills = [];
  List<String> get allSkills => _allSkills;

  Future<void> fetchAllSkills() async {
    try {
      final response = await SrankBazaar.allSkills();
      if (response != null && response.statusCode == 200) {
        final List<dynamic> categoryList = jsonDecode(response.body);
        _allSkills = List<String>.from(categoryList);
        notifyListeners(); // Notify UI to rebuild
      } else {
        _allSkills = [];
        notifyListeners();
      }
    } catch (e) {
      _allSkills = [];
      notifyListeners();
    }
  }

  Set<BusinessProfile> _allBusines = {};
  Set<BusinessProfile> get allBusines => _allBusines;

  Future<void> fetchAllBusinessList() async {
    try {
      final response = await SrankBazaar.AllBusiness();
      if (response != null && response.statusCode == 200) {
        final List<dynamic> categoryList = jsonDecode(response.body);
        _allBusines =
            categoryList.map((json) => BusinessProfile.fromJson(json)).toSet();

        notifyListeners();
      } else {
        _allBusines = {};
        notifyListeners();
      }
    } catch (e) {
      _allBusines = {};
      notifyListeners();
    }
  }

  Future<BusinessProfile?> fetchBusinessProfile(String businessId) async {
    try {
      return _allBusines.firstWhere(
        (b) => b.businessId == businessId,
      );
    } catch (e) {
      return null; // business not found
    }
  }

  List<BusinessModel> _businessList = [];
  List<BusinessModel> _businessListAprroved = [];

  List<BusinessModel> get businessList => _businessList;
  List<BusinessModel> get businessListAprroved => _businessListAprroved;

  Future<void> fetchBusinessList() async {
    try {
      final response = await SrankBazaar.businessModel(user!.srankId);
      if (response != null && response.statusCode == 200) {
        print(response.body);
        final List<dynamic> data = jsonDecode(response.body);
        _businessList = data
            .map((item) => BusinessModel.fromJson(item))
            .where((business) => business.status != 'deleted')
            .toList();
        _businessListAprroved = data
            .map((item) => BusinessModel.fromJson(item))
            .where((business) => business.status == 'approved')
            .toList();

        updateHasBusiness(_businessListAprroved);
        print(businessList[0].emailVerifed);
        notifyListeners();
      } else {}
    } catch (e) {}
  }

  bool _hasBusiness = false;

  bool get hasBusiness => _hasBusiness;

  // call this once after you update businessListApproved
  void updateHasBusiness(List<BusinessModel> businessListApproved) {
    _hasBusiness = businessListApproved.any(
      (element) => (element.status ?? '').toLowerCase() == 'approved',
    );
    notifyListeners();
  }

  User? _user;
  User? get user => _user;

  Future<void> fetchUserData({bool localUpdate = true}) async {
    try {
      final savedUser = await DBHelper.getInstance.getUserDetails();

      if (localUpdate) {
        final response = await SrankBazaar.userDetails();
        if (response != null && response.statusCode == 200) {
          final Map<String, dynamic> responseBody = jsonDecode(response.body);
          if (responseBody['status'] == true) {
            final user = User.fromJson(responseBody);
            await DBHelper.getInstance.addUserDetails(user);
            final newUser = await DBHelper.getInstance.getUserDetails();
            if (newUser != null) {
              _user = newUser;
            }
            notifyListeners();
            return;
          }
        } else {
          debugPrint("❌ Failed to load user data: ${response?.statusCode}");
        }
      }

      if (savedUser != null) {
        _user = savedUser;
        notifyListeners();
        return;
      }

      final response = await SrankBazaar.userDetails();

      if (response != null && response.statusCode == 200) {
        final Map<String, dynamic> responseBody = jsonDecode(response.body);
        if (responseBody['status'] == true) {
          final user = User.fromJson(responseBody);
          await DBHelper.getInstance.addUserDetails(user);
          final newUser = await DBHelper.getInstance.getUserDetails();
          if (newUser != null) {
            _user = newUser;
          }
          notifyListeners();
        }
      } else {
        debugPrint("❌ Failed to load user data: ${response?.statusCode}");
      }
    } catch (e) {
      debugPrint("❌ Error making the request: $e");
    }
  }

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  /// ✅ Get current FCM token
  Future<String?> getDeviceToken() async {
    try {
      final newToken = await _fcm.getToken();
      debugPrint("📲 Current FCM token: $newToken");
      return newToken;
    } catch (e) {
      debugPrint("❌ Error getting device token: $e");
      return null;
    }
  }

  /// ✅ Listen to token refresh and update server
  Future<void> listenTokenRefresh() async {
    _fcm.onTokenRefresh.listen((String newToken) async {
      debugPrint("🔄 Token refreshed: $newToken");
      if (_user != null && _user!.fcm != newToken) {
        await SrankBazaar.editProfile(
          fcmToken: newToken,
        );

        notifyListeners();
      }
    });
  }

  Future<void> initFCMToken() async {

    final newToken = await getDeviceToken();
    AuthStore.token=UserRepository.getToken();
    if (newToken != null && _user != null && _user!.fcm != newToken) {
      await SrankBazaar.editProfile(
        fcmToken: newToken,
      );
      notifyListeners();
    }
    await listenTokenRefresh();
  }

  JobSeekerProfile? _jobSeekerProfile;
  JobSeekerProfile? get jobSeekerProfile => _jobSeekerProfile;

  Future<void> fetchSeekerUserData() async {
    try {
      final response = await SrankBazaar.hrmsUserDetails(
          user!.srankId); // Ensure this returns a valid http.Response

      if (response != null && response.statusCode == 200) {
        final List<dynamic> dataList = jsonDecode(response.body);
        if (dataList.isNotEmpty) {
          _jobSeekerProfile = JobSeekerProfile.fromJson(dataList.first);
          notifyListeners(); // Notify listeners that the profile data is updated
        } else {
          debugPrint("No data found in response");
        }
      } else {
        debugPrint("Failed to load profile data: ${response?.statusCode}");
      }
    } catch (e) {
      debugPrint("Error making the request: $e");
    }
  }

  List<JobModel> _jobSeeker = [];
  List<JobModel> get jobSeeker => _jobSeeker;
  List<JobModel> _jobSeekerLatest = [];
  List<JobModel> get jobSeekerLatest => _jobSeekerLatest;

  bool _jobSeekerProgress = true;
  bool get jobSeekerProgress => _jobSeekerProgress;

  Future<void> fetchJobSeeker() async {
    _jobSeekerProgress = true;
    notifyListeners();

    try {
      final response = await SrankBazaar.JobSeeeker(user!.srankId);

      if (response != null && response.statusCode == 200) {
        final Map<String, dynamic> decoded = jsonDecode(response.body);

        if (decoded['status'] == true && decoded['data'] is List) {
          final List<JobModel> jobList = (decoded['data'] as List)
              .map((item) => JobModel.fromJson(item))
              .toList();

          _jobSeeker = jobList;

          _jobSeekerLatest = List<JobModel>.from(jobList)
            ..sort((a, b) {
              final aDate = a.createdAt;
              final bDate = b.createdAt;
              return bDate.compareTo(aDate); // Latest first
            });
        } else {
          _jobSeekerLatest = [];
        }
      } else {
        debugPrint("Failed to load job data: ${response?.statusCode}");
        _jobSeekerLatest = [];
      }
    } catch (e) {
      debugPrint("Error making the request: $e");
      _jobSeekerLatest = [];
    } finally {
      _jobSeekerProgress = false;
      notifyListeners();
    }
  }

  JobModel? fetchJobSpecific(String id) {
    try {
      return _jobSeeker.firstWhere((job) => job.jobId == int.parse(id));
    } catch (e) {
      return null; // if not found
    }
  }

  List<JobModel> _jobSearch = [];

  List<JobModel> get jobSearch => _jobSearch;

  void updateJobSearch(String query) {
    if (query.trim().isEmpty) {
      _jobSearch = List.from(_jobSeeker); // Return all jobs if search is empty
    } else {
      final lowerQuery = query.toLowerCase();
      _jobSearch = _jobSeeker.where((job) {
        return job.jobTitle.toLowerCase().contains(lowerQuery) ||
            job.companyName.toLowerCase().contains(lowerQuery) ||
            job.location.toLowerCase().contains(lowerQuery);
      }).toList();
    }
    notifyListeners();
  }

  void initializeSearchList() {
    _jobSearch = List.from(_jobSeeker);
    notifyListeners();
  }

  void setJobSeekerList(List<JobModel> jobs) {
    _jobSeeker = jobs;
    initializeSearchList(); // Also populate jobSearch initially
  }

  List<DefaultBanner> _defaultBanners = [];
  final List<String> _defaultTopBanners = [];
  final List<String> _defaultMiddleBanners = [];
  final List<String> _defaultBottomBanners = [];
  final List<String> _serviceTopBanner = [];

  List<DefaultBanner> get defaultBanners => _defaultBanners;
  List<String> get defaultTopBanners => _defaultTopBanners;
  List<String> get defaultMiddleBanners => _defaultMiddleBanners;
  List<String> get defaultBottomBanners => _defaultBottomBanners;
  List<String> get serviceTopBanner => _serviceTopBanner;

  Future<void> fetchBanners() async {
    try {
      final response =
          await SrankBazaar.defaultBanner(); // Fetch the JSON response
      if (response != null && response.statusCode == 200) {
        final List<dynamic> bannerList = jsonDecode(response.body);
        _defaultTopBanners.clear();
        _defaultMiddleBanners.clear();
        _defaultBottomBanners.clear();
        _defaultBanners =
            bannerList.map((json) => DefaultBanner.fromJson(json)).toList();
        for (var item in _defaultBanners) {
          if (item.adsettype == 'For Category Default') {
            switch (item.bcategory) {
              case '147':
                serviceTopBanner.add(item.link.toString());
                break;
            }
          }

          if (item.adsettype == 'For Dashboard Default') {
            switch (item.bcategory) {
              case '1':
                _defaultTopBanners.add(item.link.toString());
                break;
              case '2':
                _defaultMiddleBanners.add(item.link.toString());
                break;
              case '3':
                _defaultBottomBanners.add(item.link.toString());
                break;
            }
          }
        }
        fetchPurchaseBanners(
            UserRepository.getDistrict()!, UserRepository.getState()!);
        notifyListeners();
      } else {
        ("Failed to load banners: ${response!.statusCode}");
      }
    } catch (e) {
      ("Error making the request: $e");
    }
  }

  Widget showSubCategoryBanners(String id, BuildContext context) {
    List<String> showBanner = [];

    for (var item in _purchaseBanners) {
      if (item.adsettype == 'For Category' && item.bcategory == id) {
        showBanner.add(item.link.toString());
      }
    }

    // ✅ Agar purchase empty ho to default banners dikhado
    if (showBanner.isEmpty) {
      for (var item in _defaultBanners) {
        if (item.adsettype == 'For Category Default' && item.bcategory == id) {
          showBanner.add(item.link.toString());
        }
      }
    }

    if (showBanner.isEmpty) {
      showBanner.add('https://srankbazaar.com/API/adsetBanner/banner2.jpeg');
      return bannerSubCategoryShow(showBanner); // Empty container
    }

    return bannerSubCategoryShow(showBanner);
  }

  // Purchachese Banner

  List<DefaultBanner> _purchaseBanners = [];
  List<String> _purchaseTopBanners = [];
  List<String> _purchaseMiddleBanners = [];
  List<String> _purchaseBottomBanners = [];
  List<String> _purchaseServicesTopBanner = [];

  List<DefaultBanner> get purchaseBanners => _purchaseBanners;
  List<String> get purchaseTopBanners => _purchaseTopBanners;
  List<String> get purchaseMiddleBanners => _purchaseMiddleBanners;
  List<String> get purchaseBottomBanners => _purchaseBottomBanners;
  List<String> get purchaseServicesTopBanner => _purchaseServicesTopBanner;

  // Future<void> fetchPurchaseBanners() async {
  //   try {
  //     final response = await SrankBazaar.purchaseBanner('Aurangabad(BH)', 'Bihar');
  //     print("API Response: ${response?.body}");
  //
  //     if (response != null && response.statusCode == 200) {
  //       final List<dynamic> bannerList = jsonDecode(response.body);
  //
  //       // Clear old data
  //       _purchaseTopBanners.clear();
  //       _purchaseMiddleBanners.clear();
  //       _purchaseBottomBanners.clear();
  //       _purchaseServicesTopBanner.clear();
  //
  //       // Parse banners
  //       _purchaseBanners = bannerList
  //           .map((json) => DefaultBanner.fromJson(json))
  //           .toList();
  //
  //       for (var item in _purchaseBanners) {
  //         print("Banner Debug => adsettype=${item.adsettype}, bcategory=${item.bcategory}, link=${item.link}");
  //
  //         if (item.adsettype == 'For Category') {
  //           if (item.bcategory == '147') {
  //             _purchaseServicesTopBanner.add(item.link ?? '');
  //           }
  //         }
  //
  //         if (item.adsettype == 'For Dashboard') {
  //           switch (item.bcategory) {
  //             case '1':
  //               _purchaseTopBanners.add(item.link ?? '');
  //               break;
  //             case '2':
  //               _purchaseMiddleBanners.add(item.link ?? '');
  //               break;
  //             case '3':
  //               _purchaseBottomBanners.add(item.link ?? '');
  //               break;
  //           }
  //         }
  //       }
  //
  //       notifyListeners();
  //     } else {
  //       print("❌ Failed to load banners: ${response?.statusCode}");
  //     }
  //   } catch (e) {
  //     print("❌ Error making the request: $e");
  //   }
  // }

  Future<void> fetchPurchaseBanners(String city, String state) async {
    try {
      final response = await SrankBazaar.purchaseBanner(city, state);
      if (response != null && response.statusCode == 200) {
        final List<dynamic> bannerList = jsonDecode(response.body);

        // Clear old data
        _purchaseTopBanners.clear();
        _purchaseMiddleBanners.clear();
        _purchaseBottomBanners.clear();
        _purchaseServicesTopBanner.clear();

        // Parse banners
        _purchaseBanners =
            bannerList.map((json) => DefaultBanner.fromJson(json)).toList();

        for (var item in _purchaseBanners) {
          if (item.adsettype == 'For Category') {
            if (item.bcategory == '147') {
              _purchaseServicesTopBanner.add(item.link ?? '');
            }
          }

          if (item.adsettype == 'For Dashboard') {
            switch (item.bcategory) {
              case '1':
                _purchaseTopBanners.add(item.link ?? '');
                break;
              case '2':
                _purchaseMiddleBanners.add(item.link ?? '');
                break;
              case '3':
                _purchaseBottomBanners.add(item.link ?? '');
                break;
            }
          }
        }

        /// ✅ Fallback logic: if purchase list is empty, use default list
        if (_purchaseTopBanners.isEmpty) {
          _purchaseTopBanners.addAll(_defaultTopBanners);
        }
        if (_purchaseMiddleBanners.isEmpty) {
          _purchaseMiddleBanners.addAll(_defaultMiddleBanners);
        }
        if (_purchaseBottomBanners.isEmpty) {
          _purchaseBottomBanners.addAll(_defaultBottomBanners);
        }
        if (_purchaseServicesTopBanner.isEmpty) {
          _purchaseServicesTopBanner.addAll(_serviceTopBanner);
        }

        notifyListeners();
      } else {
        /// In case API fails, directly use default banners
        _purchaseTopBanners = List.from(_defaultTopBanners);
        _purchaseMiddleBanners = List.from(_defaultMiddleBanners);
        _purchaseBottomBanners = List.from(_defaultBottomBanners);
        _purchaseServicesTopBanner = List.from(_serviceTopBanner);

        notifyListeners();
      }
    } catch (e) {
      /// On error → fallback to default
      _purchaseTopBanners = List.from(_defaultTopBanners);
      _purchaseMiddleBanners = List.from(_defaultMiddleBanners);
      _purchaseBottomBanners = List.from(_defaultBottomBanners);
      _purchaseServicesTopBanner = List.from(_serviceTopBanner);

      notifyListeners();
    }
  }

  void useFallbackBanners() {
    _purchaseTopBanners = List.from(_defaultTopBanners);
    _purchaseMiddleBanners = List.from(_defaultMiddleBanners);
    _purchaseBottomBanners = List.from(_defaultBottomBanners);
    _purchaseServicesTopBanner = List.from(_serviceTopBanner);
    notifyListeners();
  }

  List<Category> _category = [];
  List<Category> get category => _category;

  Future<void> fetchCategory() async {
    try {
      final response = await SrankBazaar.category(); // Fetch the JSON response

      if (response != null && response.statusCode == 200) {
        final List<dynamic> categoryList = jsonDecode(response.body);

        _category =
            categoryList.map((json) => Category.fromJson(json)).toList();
        _category.sort((a, b) => a.categoryName.compareTo(b.categoryName));

        notifyListeners();
      } else {}
    } catch (e) {}
  }

  Category? getCategoryById(String id) {
    try {
      return _category.firstWhere((cat) => cat.id == id);
    } catch (e) {
      return null; // ID नहीं मिली तो null
    }
  }

  List<Category> _professionalSkills = [];
  List<Category> get professionalSkills => _professionalSkills;
  Future<void> fetchProfessionalSkills() async {
    try {
      final response =
          await SrankBazaar.professional(); // Fetch the JSON response

      if (response != null && response.statusCode == 200) {
        final List<dynamic> professional = jsonDecode(response.body);
        _professionalSkills =
            professional.map((json) => Category.fromJson(json)).toList();
        _professionalSkills
            .sort((a, b) => a.categoryName.compareTo(b.categoryName));
        notifyListeners();
      } else {
        ("Failed to load categories: ${response!.statusCode}");
      }
    } catch (e) {
      ("Error making the request: $e");
    }
  }

  List<Category> _categoryWise = [];
  List<Category> get categoryWise => _categoryWise;
  Future<void> fetchCategoryWise() async {
    try {
      final response =
          await SrankBazaar.categoryWise(); // Fetch the JSON response

      if (response != null && response.statusCode == 200) {
        final List<dynamic> categoryWise = jsonDecode(response.body);
        _categoryWise =
            categoryWise.map((json) => Category.fromJson(json)).toList();

        notifyListeners();
      } else {
        ("Failed to load categories: ${response!.statusCode}");
      }
    } catch (e) {
      ("Error making the request: $e");
    }
  }

  final List<NormalVideo> _filteredNormalVideosDist = [];
  List<NormalVideo> get filteredNormalVideosDist => _filteredNormalVideosDist;
  final List<ScheduledVideo> _filteredSheduleVideo = [];
  List<ScheduledVideo> get filteredSheduleVideo => _filteredSheduleVideo;

  Future<void> fetchDataVideo() async {
    try {
      final response = await SrankBazaar.YoutubeVideo();

      if (response != null && response.statusCode == 200) {
        Map<String, dynamic> jsonMap = jsonDecode(response.body);
        VideoResponse videoResponse = VideoResponse.fromJson(jsonMap);
        for (var video in videoResponse.normalVideos) {
          if (video.districtName == 'West Delhi' ||
              video.stateName == 'Uttar Pradesh') {
            _filteredNormalVideosDist.add(video);
            (_filteredNormalVideosDist[0].districtName);
          }
        }
        for (var video in videoResponse.scheduledVideos) {
          filteredSheduleVideo.add(video);
        }
        notifyListeners();
      } else {
        ("Failed to load categories: ${response!.statusCode}");
      }
    } catch (e) {
      ("Error making the request: $e");
    }
  }

  List<DigitalPoster> _DigitalPosterdata = [];
  List<DigitalPoster> get DigitalPosterdata => _DigitalPosterdata;

  Future<void> fetchDigitalPoster(User? user) async {
    try {
      final response = await SrankBazaar.digitslPopster(user);

      if (response != null && response.statusCode == 200) {
        final List<dynamic> digalposter = jsonDecode(response.body);
        bool hasApproved = _businessList.any((b) => b.status == 'approved');
        if (hasApproved) {
          _DigitalPosterdata =
              digalposter.map((json) => DigitalPoster.fromJson(json)).toList();
        } else {
          _DigitalPosterdata = digalposter
              .map((json) => DigitalPoster.fromJson(json))
              .where((poster) => poster.id != '2')
              .toList();
        }
        notifyListeners();
      } else {
        debugPrint("Failed to load digital posters: ${response?.statusCode}");
      }
    } catch (e) {
      debugPrint("Error making the request: $e");
    }
  }

//   cxhat Model Hadle
  List<MessageModel> _chatList = [];
  List<MessageModel> get chatList => _chatList;

  Future<void> chatListFun() async {
    try {
      final response = await SrankBazaar.chatList();

      if (response != null && response.statusCode == 200) {
        final List<dynamic> chatlist = jsonDecode(response.body);
        _chatList =
            chatlist.map((json) => MessageModel.fromJson(json)).toList();
        notifyListeners();
      } else {
        debugPrint("Failed to load digital posters: ${response?.statusCode}");
      }
    } catch (e) {
      debugPrint("Error making the request: $e");
    }
  }





}
