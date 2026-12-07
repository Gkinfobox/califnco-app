import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const SizedBox.shrink();

    return StreamBuilder<AppUser?>(
      stream: auth.userStream(uid),
      builder: (context, snap) {
        final u = snap.data;
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
            const SizedBox(height: 16),
            Center(
                child: Text(u?.name ?? '...',
                    style: Theme.of(context).textTheme.titleLarge)),
            Center(child: Text(u?.email ?? '')),
            const SizedBox(height: 8),
            Center(child: Chip(label: Text((u?.role ?? '').toUpperCase()))),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => auth.logout(),
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }
}