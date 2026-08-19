import 'package:flutter/material.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

void main() {
  runApp(const CustomerWebPlatform());
}

class CustomerWebPlatform extends StatelessWidget {
  const CustomerWebPlatform({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Marketplace Web',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const CustomerWebMainLayout(),
    );
  }
}

class CustomerWebMainLayout extends StatefulWidget {
  const CustomerWebMainLayout({super.key});

  @override
  State<CustomerWebMainLayout> createState() => _CustomerWebMainLayoutState();
}

class _CustomerWebMainLayoutState extends State<CustomerWebMainLayout> {
  final RestaurantRepository _restaurantRepo = MockRestaurantRepository();
  List<RestaurantModel> _restaurants = [];
  bool _isLoading = true;
  int _cartCount = 0;

  @override
  void initState() {
    super.initState();
    _loadRestaurants();
  }

  Future<void> _loadRestaurants() async {
    final res = await _restaurantRepo.getNearbyRestaurants(lat: 12.9716, lng: 77.5946);
    if (res.isSuccess) {
      setState(() {
        _restaurants = res.successOrNull!;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 70,
        title: Row(
          children: [
            const Icon(Icons.delivery_dining, color: AppColors.primary, size: 32),
            const SizedBox(width: 8),
            Text('FoodExpress Web', style: AppTypography.titleLarge.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
            const SizedBox(width: 32),
            Expanded(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 500),
                child: const TextField(
                  decoration: InputDecoration(
                    hintText: 'Search for restaurants, cuisines or dishes...',
                    prefixIcon: Icon(Icons.search),
                    contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                Badge(
                  label: Text('$_cartCount'),
                  isLabelVisible: _cartCount > 0,
                  child: IconButton(
                    icon: const Icon(Icons.shopping_bag_outlined, size: 28),
                    onPressed: () {},
                  ),
                ),
                const SizedBox(width: 8),
                AppButton(
                  text: 'SIGN IN',
                  width: 100,
                  variant: AppButtonVariant.primary,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Discover Best Food near Bengaluru', style: AppTypography.displayLarge),
                  const SizedBox(height: 24),
                  // Responsive Web Grid for Restaurants
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 360,
                      childAspectRatio: 0.95,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                    ),
                    itemCount: _restaurants.length,
                    itemBuilder: (context, index) {
                      final rest = _restaurants[index];
                      return RestaurantCard(
                        restaurant: rest,
                        onTap: () {
                          setState(() => _cartCount++);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Selected ${rest.name}')),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }
}
