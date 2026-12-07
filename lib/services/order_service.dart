import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/cart_provider.dart';
import 'email_service.dart';

class OrderService {
  final _db = FirebaseFirestore.instance;

  Future<String> placeOrder({
    required List<CartItem> items,
    required int total,
    required String address,
    required String phone,
    required String paymentMethod,
    String? paymentId,
    double? lat,
    double? lng,
  }) async {
    final user = FirebaseAuth.instance.currentUser!;
    final userDoc = await _db.collection('users').doc(user.uid).get();
    final u = userDoc.data() ?? {};

    final ref = await _db.collection('orders').add({
      'userId': user.uid,
      'userName': u['name'] ?? '',
      'userEmail': u['email'] ?? '',
      'userRole': u['role'] ?? 'customer',
      'phone': phone,
      'items': items
          .map((i) => {
        'productId': i.product.id,
        'name': i.product.name,
        'imageUrl': i.product.imageUrl,
        'price': i.product.priceFor(u['role'] == 'dealer'),
        'qty': i.qty,
      })
          .toList(),
      'total': total,
      'status': 'placed', // placed -> confirmed -> shipped -> delivered / cancelled
      'paymentMethod': paymentMethod,
      'paymentId': paymentId,
      'address': {'text': address, 'lat': lat, 'lng': lng},
      'createdAt': FieldValue.serverTimestamp(),
    });
    EmailService.sendOrderEmail(
      toEmail: (u['email'] ?? user.email ?? '') as String,
      name: (u['name'] ?? '') as String,
      orderId: ref.id.substring(0, 6).toUpperCase(),
      total: total,
      items: items.map((i) => '${i.product.name} x ${i.qty}').join(', '),
      payment: paymentMethod,
    );
    return ref.id;

  }

  // Sorted in the app to avoid needing a Firestore composite index.
  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>> myOrders() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _db
        .collection('orders')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((s) {
      final docs = s.docs.toList();
      docs.sort((a, b) {
        final ta = (a.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ??
            DateTime.now().millisecondsSinceEpoch;
        final tb = (b.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ??
            DateTime.now().millisecondsSinceEpoch;
        return tb.compareTo(ta);
      });
      return docs;
    });
  }
}