import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/order_service.dart';
import '../utils/constants.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  Color _color(String s) => switch (s) {
    'placed' => Colors.orange,
    'confirmed' => Colors.blue,
    'shipped' => Colors.indigo,
    'delivered' => Colors.green,
    'cancelled' => Colors.red,
    _ => Colors.grey,
  };

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
      stream: OrderService().myOrders(),
      builder: (context, snap) {
        if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snap.data!;
        if (docs.isEmpty) return const Center(child: Text('No orders yet'));
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (_, i) {
            final d = docs[i].data();
            final items = (d['items'] as List?) ?? [];
            final status = (d['status'] ?? 'placed') as String;
            final ts = (d['createdAt'] as Timestamp?)?.toDate();
            return Card(
              child: ExpansionTile(
                title: Text('Order #${docs[i].id.substring(0, 6).toUpperCase()}'),
                subtitle: Text(
                    '${rupees((d['total'] ?? 0) as int)}  •  ${ts == null ? 'just now' : '${ts.day}/${ts.month}/${ts.year}'}'),
                trailing: Chip(
                  label: Text(status.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 11)),
                  backgroundColor: _color(status),
                  visualDensity: VisualDensity.compact,
                ),
                children: [
                  ...items.map((it) => ListTile(
                    dense: true,
                    title: Text('${it['name']}'),
                    trailing: Text('x ${it['qty']}'),
                  )),
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.location_on_outlined, size: 18),
                    title: Text('${(d['address'] as Map?)?['text'] ?? ''}'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}