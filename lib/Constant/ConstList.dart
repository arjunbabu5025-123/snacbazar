// class Item {
//   final String title;
//   final IconData iconData;
//   final String desc;
//
//   Item({required this.title, required this.iconData, required this.desc});
// }
//
// final List<Item> buisenessList = [
//   Item(
//     title: "myBusiness",
//     iconData: Icons.business,
//     desc: 'View and manage your registered businesses',
//   ),
//   Item(
//     title: "addBusiness",
//     iconData: Icons.add_business_outlined,
//     desc: 'Register a new business with details',
//   ),
//   Item(
//     title: "businessCertificate",
//     iconData: Icons.cabin,
//     desc: 'Download and verify your business certificate',
//   ),
// ];

class PopularItem {
  final String id;
  final String title;
  final String imagePath;
  final String childId;
  final String metaDescription;

  PopularItem({
    required this.id,
    required this.title,
    required this.imagePath,
    required this.childId,
    required this.metaDescription,
  });

  // Convert PopularItem to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id.isEmpty ? "" : id,
      'title': title.isEmpty ? "" : title,
      'imagePath': imagePath.isEmpty ? "" : imagePath,
      'childId': childId.isEmpty ? "" : childId,
      'metaDescription': metaDescription.isEmpty ? "" : metaDescription,
    };
  }
}

final List<PopularItem> popularItem = [
  PopularItem(
    id: "276",
    title: "automobile",
    imagePath: "assets/Populer_Image/automobile-logo.png",
    childId: "1",
    metaDescription:
        "Top car dealership services in India: New & used car sales, financing, trade-ins, after-sales support, and vehicle appraisal all in one place.",
  ),
  PopularItem(
    id: "21",
    title: "education",
    imagePath: "assets/Populer_Image/education.png",
    childId: "1",
    metaDescription:
        "Top Educational Services in Delhi, India: Get the best training services in Sports and Computer Skills, Coaching Classes, and Leading Education Consultants near you. Join now.",
  ),
  PopularItem(
    id: "143",
    title: "grocery-general-store",
    imagePath: "assets/Populer_Image/grocery.png",
    childId: "0",
    metaDescription:
        "Online Grocery Store in Delhi, India: Srankbazaar provides online grocery services. Shop for groceries, fresh fruits & vegetables, meat, eggs & fish.",
  ),
  PopularItem(
    id: "146",
    title: "hotel",
    imagePath: "assets/Populer_Image/hotel.png",
    childId: "0",
    metaDescription:
        "Srankbazaar offers online booking of the best hotels in India. Book luxury hotels at great prices. Clean, safe, and hygienic stays with free amenities.",
  ),
  PopularItem(
    id: "272",
    title: "jewellery",
    imagePath: "assets/Populer_Image/jewellery.png",
    childId: "0",
    metaDescription:
        "Experience exceptional quality & craftsmanship with our fine jewellery online collection in India. Engagement rings, wedding bands & more.",
  ),
  PopularItem(
    id: "5",
    title: "mobile",
    imagePath: "assets/Populer_Image/mobile.png",
    childId: "1",
    metaDescription:
        "Find the best mobile phone repair shops in India on SrankBazaar. Certified technicians, 30-day warranty, and free pickup & drop service.",
  ),
  PopularItem(
    id: "1",
    title: "restaurant",
    imagePath: "assets/Populer_Image/restaurant.png",
    childId: "0",
    metaDescription:
        "Discover the best restaurants and dhabas near you with SrankBazaar. Browse top-rated dining spots, check menus, and enjoy local delicacies.",
  ),
  PopularItem(
    id: "171",
    title: "vegetable-fruits",
    imagePath: "assets/Populer_Image/vegetables.png",
    childId: "0",
    metaDescription:
        "Find fresh vegetables and fruits suppliers in Delhi, India. Order organic produce with express doorstep delivery, chemical-free and fresh.",
  ),
];
