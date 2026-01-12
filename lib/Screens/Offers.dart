import '../Comptech.dart';
import '../CustomHelperClass/DecorationFuntion.dart';
import '../Model/Dynamic/OfferProduct.dart';
import '../StateManagement/CustomProvider.dart';
import '../StateManagement/CustomScrollProvider.dart';
import '../StateManagement/UpdateFlowChartProvider.dart';
import '../UserRepository.dart';
import 'AccountSetting/BackEnd/AccountProvider.dart';

class UserOffer extends StatefulWidget {
  const UserOffer({super.key});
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
              padding: EdgeInsets.only(left: 20, bottom: 5, top: 5),
              child: Text(
                'offers'.tr,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            // Offer Grid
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
                      return Center(
                        child: Text('no_offer_available'.tr),
                      );
                    } else {
                      final products = snapshot.data!;
                      return GridView.builder(
                        gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 0,
                          mainAxisSpacing: 15,
                          childAspectRatio: 0.9,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];

                          // ✅ Safe discount parsing & clamping
                          int discount = 0;
                          try {
                            discount = int.parse(product.productDiscount);
                          } catch (e) {
                            discount = 0;
                          }
                          if (discount < 0) discount = 0;
                          if (discount > 100) discount = 100;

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
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 11.0),
                              child: Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                elevation: 4,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Stack(
                                    children: [
                                      FadeInImage(
                                        placeholder: const AssetImage(
                                            'assets/images/logo1.jpeg'),
                                        image: NetworkImage(product.productImage),
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                      ),

                                      // ✅ Offer Tag (original color, safe discount)
                                      Positioned(
                                        top: 8,
                                        left: 8,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: Color(0xFF870039), // unchanged
                                            borderRadius: BorderRadius.circular(12),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black26,
                                                blurRadius: 6,
                                                offset: Offset(2, 2),
                                              )
                                            ],
                                          ),
                                          child: Text(
                                            "$discount% OFF",
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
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
