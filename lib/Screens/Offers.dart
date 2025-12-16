import 'package:flutter/material.dart';
import 'package:srankbazaar/SrankBazaar.dart';

import '../Comptech.dart';
import '../CustomHelperClass/DecorationFuntion.dart';
import '../Model/Dynamic/OfferProduct.dart';
import '../StateManagement/CustomProvider.dart';
import '../StateManagement/CustomScrollProvider.dart';
import '../StateManagement/UpdateFlowChartProvider.dart';
import '../UserRepository.dart';
import 'AccountSetting/BackEnd/AccountProvider.dart';

class UserOffer extends StatefulWidget {
  const UserOffer({Key? key}) : super(key: key);
  @override
  _UserOfferState createState() => _UserOfferState();
}

class _UserOfferState extends State<UserOffer> {
  late Future<List<Product>> futureProducts;

  @override
  void initState() {
    super.initState();
    Provider.of<UserProvider>(context, listen: false).fetchAllBusinessList();
    futureProducts = SrankBazaar.fetchProducts();
  }

  Future<void> _refreshData() async {
    futureProducts = SrankBazaar.fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        gradient: appMainVerticalGradient,
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.only(left: 20, bottom: 5, top: 5),
              child: Text(
                'Offers',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            // Chat list
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshData,
                child: FutureBuilder<List<Product>>(
                  future: futureProducts,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    } else if (snapshot.hasError) {
                      return Center(
                        child: Text('Error: ${snapshot.error}'),
                      );
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Text('No Offer available.'),
                      );
                    } else {
                      final products = snapshot.data!;
                      return GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12.0,
                          mainAxisSpacing: 12.0,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return InkWell(
                            onTap: () async {
                              if (UserRepository.getSUID() == null) {
                                Get.toNamed('/login');
                                return;
                              }
                              SrankBazaar.championUpdate(
                                  businessId: product.businessId,
                                  clickedSrankId: UserRepository.getSUID());
                              final scrollProvider =
                                  Provider.of<ScrollStateProvider>(context,
                                      listen: false);
                              scrollProvider
                                  .reviewModelMessFun(product.businessId);
                              scrollProvider.reviewCountFun(product.businessId);
                              Provider.of<CustomProvider>(context,
                                      listen: false)
                                  .resetAll();
                              Provider.of<TabProvider>(context, listen: false)
                                  .resetIndex();
                              final item = await Provider.of<UserProvider>(
                                      context,
                                      listen: false)
                                  .fetchBusinessProfile(product.businessId);

                              final results = await Future.wait([
                                SrankBazaar.businessShowImage(
                                    product.businessId),
                                SrankBazaar.businessViewService(
                                    product.businessId),
                                SrankBazaar.businessViewProduct(
                                    product.businessId),
                              ]);

                              Get.toNamed(
                                '/showBusinessDetails/${Uri.encodeComponent(item!.businessName.toString())}',
                                arguments: {
                                  '/businessProfile': item,
                                  '/businessImage': results[0],
                                  '/businessViewService': results[1],
                                  '/businessProduct': results[2],
                                },
                              );
                            },
                            child: Stack(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(15.0),
                                  child: FadeInImage(
                                    placeholder: const AssetImage(
                                        'assets/images/logo1.jpeg'),
                                    image: NetworkImage(product.productImage),
                                    fit: BoxFit.scaleDown,
                                    width: double.infinity,
                                  ),
                                ),

                                // ⭐ Modern Price Tag Offer Badge
                                Positioned(
                                  top: 10,
                                  left: 10,
                                  child: ClipPath(
                                    clipper: PriceTagClipper(),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.orangeAccent.shade700,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 4,
                                            offset: Offset(2, 2),
                                          )
                                        ],
                                      ),
                                      child: Text(
                                        "${product.productDiscount}% OFF",
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PriceTagClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path();

    // Start at top-left
    path.moveTo(0, 0);

    // Top right with small cut
    path.lineTo(size.width - 12, 0);

    // Right middle sharp point
    path.lineTo(size.width, size.height / 2);

    // Bottom right cut
    path.lineTo(size.width - 12, size.height);

    // Bottom left
    path.lineTo(0, size.height);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
