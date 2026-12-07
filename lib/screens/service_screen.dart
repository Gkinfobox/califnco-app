import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ServiceScreen extends StatefulWidget {
  const ServiceScreen({super.key});
  @override
  State<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServiceScreen> {
  static const _types = ['Installation', 'Repair', 'Filter / membrane change', 'Annual maintenance'];
  final _formKey = GlobalKey<FormState>();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  String _type = _types[0];
  DateTime? _date;
  bool _loading = false;

  @override
  void dispose() {
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
        context: context,
        initialDate: DateTime.now().add(const Duration(days: 1)),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 90)));
    if (d != null) setState(() => _date = d);
  }

  Future<void> _book() async {
    if (!_formKey.currentState!.validate()) return;
    if (_date == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Pick a date')));
      return;
    }
    setState(() => _loading = true);
    try {
      final user = FirebaseAuth.instance.currentUser!;
      final u = (await FirebaseFirestore.instance.collection('users').doc(user.uid).get()).data() ?? {};
      await FirebaseFirestore.instance.collection('serviceBookings').add({
        'userId': user.uid,
        'userName': u['name'] ?? '',
        'phone': u['phone'] ?? '',
        'type': _type,
        'date': Timestamp.fromDate(_date!),
        'address': _address.text.trim(),
        'notes': _notes.text.trim(),
        'status': 'requested',
        'createdAt': FieldValue.serverTimestamp(),
      });
      _address.clear();
      _notes.clear();
      setState(() => _date = null);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Service requested')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Form(
        key: _formKey,
        child: Column(children: [
          DropdownButtonFormField<String>(
            value: _type,
            decoration: const InputDecoration(labelText: 'Service type', border: OutlineInputBorder()),
            items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
            onChanged: (v) => setState(() => _type = v!),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today),
            label: Text(_date == null
                ? 'Pick a date'
                : '${_date!.day}/${_date!.month}/${_date!.year}'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _address,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Service address', border: OutlineInputBorder()),
            validator: (v) => (v == null || v.trim().length < 10) ? 'Enter a full address' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _notes,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Notes (optional)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: _loading ? null : _book,
              child: const Text('Book service'),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 24),
      Text('My bookings', style: Theme.of(context).textTheme.titleMedium),
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('serviceBookings')
            .where('userId', isEqualTo: uid)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Padding(padding: EdgeInsets.all(16), child: LinearProgressIndicator());
          final docs = snap.data!.docs;
          if (docs.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text('No bookings yet'));
          return Column(
            children: docs.map((d) {
              final b = d.data();
              final dt = (b['date'] as Timestamp?)?.toDate();
              return Card(
                child: ListTile(
                  title: Text('${b['type']}'),
                  subtitle: Text('${dt == null ? '' : '${dt.day}/${dt.month}/${dt.year}'} • ${b['address']}'),
                  trailing: Chip(label: Text('${b['status']}'.toUpperCase(), style: const TextStyle(fontSize: 11))),
                ),
              );
            }).toList(),
          );
        },
      ),
    ]);
  }
}