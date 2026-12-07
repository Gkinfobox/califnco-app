import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../utils/constants.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  final bool isDealer;
  const CartScreen({super.key, required this.isDealer});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final min = isDealer ? dealerMinQty : 1;
    return Scaffold(
      appBar: AppBar(title: const Text('Your cart')),
      body: cart.items.isEmpty
          ? const Center(child: Text('Your cart is empty'))
          : Column(children: [
        Expanded(
          child: ListView.separated(
            itemCount: cart.items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final it = cart.items[i];
              final price = it.product.priceFor(isDealer);
              return ListTile(
                leading: SizedBox(
                  width: 56,
                  child: Image.network(it.product.imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                          Icons.water_drop_outlined, color: Colors.grey)),
                ),
                title: Text(it.product.name,
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                subtitle: Text('${rupees(price)} x ${it.qty}'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: it.qty > min
                          ? () => cart.setQty(it.product.id, it.qty - 1)
                          : null),
                  Text('${it.qty}'),
                  IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: it.qty < it.product.stock
                          ? () => cart.setQty(it.product.id, it.qty + 1)
                          : null),
                  IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => cart.remove(it.product.id)),
                ]),
              );
            },
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Total'),
                Text(rupees(cart.total(isDealer)),
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
              ]),
              const Spacer(),
              FilledButton(
                onPressed: () =>
                    Navigator.push(context, MaterialPageRoute(
                        builder: (_) => CheckoutScreen(isDealer: isDealer))),
                child: const Text('Checkout'),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}