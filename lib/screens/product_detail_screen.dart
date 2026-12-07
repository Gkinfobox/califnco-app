import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../utils/constants.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final bool isDealer;
  const ProductDetailScreen(
      {super.key, required this.product, required this.isDealer});
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late int _qty = widget.isDealer ? dealerMinQty : 1;
  int get _min => widget.isDealer ? dealerMinQty : 1;

  void _zoom() {
    showDialog(
      context: context,
      builder: (_) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(children: [
          Center(
            child: InteractiveViewer(
              maxScale: 5,
              child: Image.network(
                  widget.product.imageUrl.replaceAll('w_600', 'w_1200'),
                  errorBuilder: (_, __, ___) => const Icon(
                      Icons.water_drop_outlined,
                      size: 80,
                      color: Colors.white54)),
            ),
          ),
          Positioned(
            top: 32,
            right: 8,
            child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context)),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final price = p.priceFor(widget.isDealer);
    return Scaffold(
      appBar: AppBar(title: Text(p.category)),
      body: ListView(children: [
        GestureDetector(
          onTap: _zoom,
          child: Container(
            height: 300,
            color: Colors.white,
            child: Image.network(p.imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Center(
                    child: Icon(Icons.water_drop_outlined,
                        size: 80, color: Colors.grey))),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 4),
          child: Center(
              child: Text('Tap image to zoom',
                  style: TextStyle(fontSize: 12, color: Colors.grey))),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Row(children: [
              Text(rupees(price),
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary)),
              if (widget.isDealer) ...[
                const SizedBox(width: 12),
                Text(rupees(p.price),
                    style: const TextStyle(
                        color: Colors.grey,
                        decoration: TextDecoration.lineThrough)),
              ],
            ]),
            const SizedBox(height: 4),
            Text(p.stock > 0 ? 'In stock (${p.stock})' : 'Out of stock',
                style: TextStyle(
                    color: p.stock > 0 ? Colors.green : Colors.red)),
            const SizedBox(height: 16),
            Text(p.description),
            if (widget.isDealer)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text('Minimum order: $dealerMinQty units',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
            const SizedBox(height: 24),
            Row(children: [
              IconButton.outlined(
                  onPressed: _qty > _min ? () => setState(() => _qty--) : null,
                  icon: const Icon(Icons.remove)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('$_qty', style: const TextStyle(fontSize: 18)),
              ),
              IconButton.outlined(
                  onPressed:
                  _qty < p.stock ? () => setState(() => _qty++) : null,
                  icon: const Icon(Icons.add)),
              const Spacer(),
              Text(rupees(price * _qty),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: p.stock >= _min
                    ? () {
                  context.read<CartProvider>().add(p, _qty);
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${p.name} added to cart')));
                  Navigator.pop(context);
                }
                    : null,
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Add to cart'),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}