import 'package:flutter/material.dart';

import 'package:bazar_app/api/platzi_api.dart';
import 'package:bazar_app/screens/my_account_sreen.dart';
import 'package:bazar_app/screens/signin_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _userName;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final name = await PlatziApi.userName();
    if (!mounted) return;
    setState(() => _userName = name);
  }

  Future<void> _logout() async {
    if (_isLoggingOut) return;
    setState(() => _isLoggingOut = true);
    try {
      await PlatziApi().logout();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const BazarSignInScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _isLoggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            // Title
            const Center(
              child: Text(
                'Profile',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // User Info Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  // Avatar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 60,
                      height: 60,
                      color: const Color(0xFFF0E6FF),
                      child: Image.network(
                        'https://api.dicebear.com/7.x/adventurer/png?seed=JohnDoe',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.person,
                            size: 36,
                            color: Color(0xFF6B3FA0),
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(width: 14),

                  // Name
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (_userName == null || _userName!.trim().isEmpty)
                              ? 'Guest'
                              : _userName!.trim(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Logout Button
                  TextButton(
                    onPressed: _isLoggingOut ? null : _logout,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      _isLoggingOut ? 'Logging out...' : 'Logout',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFE53935),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Divider
            const Divider(color: Color(0xFFF0F0F0), thickness: 1, height: 1),

            // My Account Row
            InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MyAccountScreen()),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                child: Row(
                  children: const [
                    Icon(
                      Icons.person_outline,
                      size: 22,
                      color: Color(0xFF1A1A2E),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'My Account',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: 22,
                      color: Color(0xFF9E9E9E),
                    ),
                  ],
                ),
              ),
            ),

            // Divider
            const Divider(color: Color(0xFFF0F0F0), thickness: 1, height: 1),
          ],
        ),
      ),
    );
  }
}