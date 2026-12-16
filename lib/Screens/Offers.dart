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
    futureProducts = SrankBazaar.fetchProducts();
  }

  Future<void> _refreshData() async {
    futureProducts = SrankBazaar.fetchProducts();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'offers'.tr,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
            Text(
              'Exclusive deals for you',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        toolbarHeight: 70,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshData,
          color: const Color(0xFF007BFF),
          child: FutureBuilder<List<Product>>(
            future: futureProducts,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _buildShimmerLoading();
              } else if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 48, color: Colors.red.shade300),
                      const SizedBox(height: 16),
                      Text('Error: ${snapshot.error}'),
                    ],
                  ),
                );
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.local_offer_outlined, size: 64, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text(
                        'no_offer_available'.tr,
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                      ),
                    ],
                  ),
                );
              } else {
                final products = snapshot.data!;
                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return _buildOfferCard(product);
                  },
                );
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildOfferCard(Product product) {
    int discount = 0;
    try {
      discount = int.parse(product.productDiscount);
    } catch (e) {
      discount = 0;
    }
    discount = discount.clamp(0, 100);

    return InkWell(
      onTap: () async {
        if (UserRepository.getSUID() == null) {
          Get.toNamed('/login');
          return;
        }
        SrankBazaar.championUpdate(
            businessId: product.businessId,
            clickedSrankId: UserRepository.getSUID());
        
        final scrollProvider = Provider.of<ScrollStateProvider>(context, listen: false);
        scrollProvider.reviewModelMessFun(product.businessId);
        scrollProvider.reviewCountFun(product.businessId);
        Provider.of<CustomProvider>(context, listen: false).resetAll();
        Provider.of<TabProvider>(context, listen: false).resetIndex();
        
        final item = await Provider.of<UserProvider>(context, listen: false)
            .fetchBusinessProfile(product.businessId);

        if (item == null) return;

        final results = await Future.wait([
          SrankBazaar.businessShowImage(product.businessId),
          SrankBazaar.businessViewService(product.businessId),
          SrankBazaar.businessViewProduct(product.businessId),
        ]);

        Get.toNamed(
          '/showBusinessDetails/${Uri.encodeComponent(item.businessName.toString())}',
          arguments: {
            '/businessProfile': item,
            '/businessImage': results[0],
            '/businessViewService': results[1],
            '/businessProduct': results[2],
          },
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              FadeInImage(
                placeholder: ResizeImage(
                  const AssetImage('assets/images/logo1.jpeg'),
                  width: 200,
                ),
                image: ResizeImage(
                  NetworkImage(product.productImage),
                  width: 400,
                ),
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE31E24),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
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
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.6),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.verified, size: 14, color: Colors.greenAccent),
                      SizedBox(width: 4),
                      Text(
                        "Verified Deal",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFEEEEEE),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
      },
    );
  }
}
