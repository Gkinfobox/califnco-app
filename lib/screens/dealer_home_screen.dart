import 'package:flutter/material.dart';
import '../widgets/profile_view.dart';
import 'catalog_screen.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import 'cart_screen.dart';
import 'orders_screen.dart';

class DealerHomeScreen extends StatefulWidget {
  const DealerHomeScreen({super.key});
  @override
  State<DealerHomeScreen> createState() => _DealerHomeScreenState();
}

class _DealerHomeScreenState extends State<DealerHomeScreen> {
  int _index = 0;

  static const _titles = ['Wholesale Shop', 'Bulk Orders', 'Profile'];

  final _pages = const [
    CatalogScreen(isDealer: true),
    OrdersScreen(),
    ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
          actions: [
            Consumer<CartProvider>(
              builder: (context, cart, _) => IconButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CartScreen(isDealer: false))),
                icon: Badge(
                    isLabelVisible: cart.count > 0,
                    label: Text('${cart.count}'),
                    child: const Icon(Icons.shopping_cart_outlined)),
              ),
            ),
          ],
      ),
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.storefront), label: 'Shop'),
          NavigationDestination(icon: Icon(Icons.inventory_2), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}