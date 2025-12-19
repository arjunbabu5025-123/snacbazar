// class UserProfile {
//   String name;
//   String email;
//   String mobile;
//   String address;
//   String occupation;
//
//   UserProfile({
//     required this.name,
//     required this.email,
//     required this.mobile,
//     required this.address,
//     required this.occupation,
//   });
//
//   /// Converts the model to a map for API usage.
//   /// Includes FCM only if it's non-null and non-empty.
//   Map<String, String> toMap(String userId, {String? fcm}) {
//     final Map<String, String> data = {
//       "userId": userId,
//       "name": name,
//       "email": email,
//       "mobile": mobile,
//       "address": address,
//       "occupation": occupation,
//     };
//
//     if (fcm != null && fcm.isNotEmpty) {
//       data["fcm"] = fcm;
//     }
//
//     return data;
//   }
// }
class UserProfileUpdate {
  String? name;
  String? email;
  String? mobile;
  String? address;
  String? occupation;

  UserProfileUpdate({
    this.name,
    this.email,
    this.mobile,
    this.address,
    this.occupation,
  });

  Map<String, String> toMap(String userId, {String? fcm, String? verifyEmail}) {
    final map = {"userId": userId};

    if (name != null) map["name"] = name!;
    if (email != null) map["email"] = email!;
    if (mobile != null) map["mobile"] = mobile!;
    if (address != null) map["address"] = address!;
    if (occupation != null) map["occupation"] = occupation!;
    if (fcm != null && fcm.isNotEmpty) map["fcm"] = fcm;
    if (verifyEmail != null && verifyEmail.isNotEmpty) {
      map["verifyemail"] = verifyEmail;
    }

    return map;
  }
}
