import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class PendingScreen extends StatelessWidget {
  final bool rejected;
  const PendingScreen({super.key, this.rejected = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  rejected ? Icons.cancel_outlined : Icons.hourglass_top,
                  size: 80,
                  color: rejected ? Colors.red : Colors.orange,
                ),
                const SizedBox(height: 16),
                Text(
                  rejected ? 'Application rejected' : 'Awaiting approval',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  rejected
                      ? 'Your dealer application was not approved. Please contact support.'
                      : 'Your dealer account is waiting for admin approval. This screen updates automatically once approved.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () => AuthService().logout(),
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}