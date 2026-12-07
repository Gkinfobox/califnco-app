import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../providers/cart_provider.dart';
import '../services/order_service.dart';
import '../utils/constants.dart';
import 'map_picker_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final bool isDealer;
  const CheckoutScreen({super.key, required this.isDealer});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  late final Razorpay _rz;
  String _method = 'ONLINE';
  double? _lat, _lng;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _rz = Razorpay();
    _rz.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onSuccess);
    _rz.on(Razorpay.EVENT_PAYMENT_ERROR, _onError);
  }

  @override
  void dispose() {
    _rz.clear();
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _msg(String t) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));
  }

  Future<void> _save(String method, String? paymentId) async {
    final cart = context.read<CartProvider>();
    try {
      final id = await OrderService().placeOrder(
        items: cart.items,
        total: cart.total(widget.isDealer),
        address: _address.text.trim(),
        phone: _phone.text.trim(),
        paymentMethod: method,
        paymentId: paymentId,
        lat: _lat,
        lng: _lng,
      );
      cart.clear();
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
      _msg('Order placed! #${id.substring(0, 6).toUpperCase()}');
    } catch (e) {
      _msg('Could not save order: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onSuccess(PaymentSuccessResponse r) => _save('Razorpay', r.paymentId);

  void _onError(PaymentFailureResponse r) {
    if (mounted) setState(() => _loading = false);
    _msg('Payment failed: ${r.message ?? 'cancelled'}');
  }

  Future<void> _pay() async {
    final total = context.read<CartProvider>().total(widget.isDealer);
    try {
      final res = await http.post(
        Uri.parse('$apiBase/api/razorpay-order'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'amount': total * 100}),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode != 200) {
        throw data['error']?['description'] ?? 'Could not create payment';
      }
      _rz.open({
        'key': razorpayKeyId,
        'amount': total * 100,
        'order_id': data['id'],
        'name': 'Califnco Water Store',
        'description': 'Order payment',
        'prefill': {
          'contact': _phone.text.trim(),
          'email': FirebaseAuth.instance.currentUser?.email ?? '',
        },
        'theme': {'color': '#2563EB'},
      });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
      _msg('$e');
    }
  }

  Future<void> _place() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    if (_method == 'ONLINE') {
      await _pay();
    } else {
      await _save('COD', null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Order summary', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...cart.items.map((i) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(children: [
                Expanded(child: Text('${i.product.name} x ${i.qty}')),
                Text(rupees(i.product.priceFor(widget.isDealer) * i.qty)),
              ]),
            )),
            const Divider(height: 24),
            Row(children: [
              const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              Text(rupees(cart.total(widget.isDealer)),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ]),
            const SizedBox(height: 24),
            Text('Delivery details', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.map_outlined),
              label: Text(_lat == null ? 'Pick on map' : 'Location selected'),
              onPressed: () async {
                final r = await Navigator.push<Map<String, dynamic>>(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const MapPickerScreen()));
                if (r != null) {
                  setState(() {
                    _address.text = r['address'];
                    _lat = r['lat'];
                    _lng = r['lng'];
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: 'Delivery address', border: OutlineInputBorder()),
              validator: (v) =>
              (v == null || v.trim().length < 10) ? 'Enter a full address' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                  labelText: 'Phone', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().length < 10)
                  ? 'Enter a valid phone number'
                  : null,
            ),
            const SizedBox(height: 16),
            Text('Payment', style: Theme.of(context).textTheme.titleMedium),
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              value: 'ONLINE',
              groupValue: _method,
              onChanged: (v) => setState(() => _method = v!),
              title: const Text('Pay online (Razorpay)'),
              subtitle: const Text('Cards, UPI, netbanking (test mode)'),
            ),
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              value: 'COD',
              groupValue: _method,
              onChanged: (v) => setState(() => _method = v!),
              title: const Text('Cash on delivery'),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _loading ? null : _place,
                child: _loading
                    ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(_method == 'ONLINE' ? 'Pay & place order' : 'Place order'),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}