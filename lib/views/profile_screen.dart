
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 24),
            const CircleAvatar(
              radius: 42,
              child: Icon(
                Icons.person_outline,
                size: 48,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Student Account',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text('CampusGuide Demo Profile'),
            const SizedBox(height: 32),
            const Card(
              child: ListTile(
                leading: Icon(Icons.person_outline),
                title: Text('Account Information'),
                subtitle: Text('Demo student profile'),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Log Out'),
                subtitle: const Text('Available with future login support'),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Login and logout are not available in this prototype.',
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
