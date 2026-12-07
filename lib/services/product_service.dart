import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductService {
  final _db = FirebaseFirestore.instance;

  Stream<List<Product>> products() => _db
      .collection('products')
      .where('active', isEqualTo: true)
      .snapshots()
      .map((s) {
    final list = s.docs.map((d) => Product.fromMap(d.id, d.data())).toList();
    list.sort((a, b) => a.name.compareTo(b.name)); // sorted here to avoid a Firestore index
    return list;
  });
}