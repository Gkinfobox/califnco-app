import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../utils/constants.dart';
import '../utils/seed_products.dart';
import 'product_detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  final bool isDealer;
  const CatalogScreen({super.key, required this.isDealer});
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  static const _cats = ['All', 'Purifiers', 'Dispensers', 'Pumps', 'Filters', 'Spares'];
  String _cat = 'All';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
        child: TextField(
          decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search products',
              border: OutlineInputBorder(),
              isDense: true),
          onChanged: (v) => setState(() => _query = v.toLowerCase()),
        ),
      ),
      SizedBox(
        height: 48,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          children: _cats
              .map((c) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: ChoiceChip(
                label: Text(c),
                selected: _cat == c,
                onSelected: (_) => setState(() => _cat = c)),
          ))
              .toList(),
        ),
      ),
      Expanded(
        child: StreamBuilder<List<Product>>(
          stream: ProductService().products(),
          builder: (context, snap) {
            if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final all = snap.data!;
            if (all.isEmpty) {
              return Center(
                child: kDebugMode
                    ? FilledButton(
                    onPressed: seedProducts,
                    child: const Text('Load sample products (dev only)'))
                    : const Text('No products yet'),
              );
            }
            final list = all
                .where((p) => _cat == 'All' || p.category == _cat)
                .where((p) => p.name.toLowerCase().contains(_query))
                .toList();
            if (list.isEmpty) return const Center(child: Text('No matching products'));
            return GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.68),
              itemCount: list.length,
              itemBuilder: (_, i) => _ProductCard(p: list[i], isDealer: widget.isDealer),
            );
          },
        ),
      ),
    ]);
  }
}

class _ProductCard extends StatelessWidget {
  final Product p;
  final bool isDealer;
  const _ProductCard({required this.p, required this.isDealer});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => ProductDetailScreen(product: p, isDealer: isDealer))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Container(
              width: double.infinity,
              color: Colors.white,
              child: Image.network(
                p.imageUrl,
                fit: BoxFit.contain,
                loadingBuilder: (c, child, prog) => prog == null
                    ? child
                    : const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                errorBuilder: (_, __, ___) =>
                const Center(child: Icon(Icons.water_drop_outlined, size: 48, color: Colors.grey)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(rupees(p.priceFor(isDealer)),
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary)),
              if (isDealer)
                Text('Retail ${rupees(p.price)}',
                    style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        decoration: TextDecoration.lineThrough)),
            ]),
          ),
        ]),
      ),
    );
  }
}