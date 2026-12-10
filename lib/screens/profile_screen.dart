import 'dart:convert';
import 'package:flutter/material.dart';
import '../network/firebase_auth_service.dart';
import '../network/user_service.dart';
import '../wedgits/confirm_bottom_sheet.dart';
import 'favorites.dart';
import 'fill_profile.dart';
import 'info_page.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';
import 'signin.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Widget _item(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, size: 22, color: Color(0xff2C3A52)),
          title: Text(title, style: TextStyle(fontSize: 14)),
          trailing: Icon(Icons.chevron_right, size: 20),
          onTap: onTap,
        ),
        const Divider(height: 1, color: Color(0xFFE8EAED)),
      ],
    );
  }

  void _push(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }

  ImageProvider? _profileImage(String? img) {
    if (img == null || img.isEmpty) return null;
    try {
      return MemoryImage(base64Decode(img));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(automaticallyImplyLeading: false, title: Text("Profile")),
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: UserService.profileStream(),
        builder: (context, snapshot) {
          final data = snapshot.data;
          final name = data?['name'] ?? data?['nickname'] ?? '';
          final email = data?['email'] ?? '';
          final imageProvider = _profileImage(data?['image']?.toString());

          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 55,
                  backgroundColor: Color(0xFFD6E2FF),
                  backgroundImage: imageProvider,
                  child: imageProvider == null
                      ? Icon(Icons.person, size: 60, color: Color(0xFF1F2A3C))
                      : null,
                ),
              ),
              SizedBox(height: 12),
              Center(
                child: Text(
                  name,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              Center(
                child: Text(
                  email,
                  style: TextStyle(fontSize: 15, color: Color(0xFF9AA0A6)),
                ),
              ),
              const SizedBox(height: 20),
              _item(
                context,
                icon: Icons.person_outline,
                title: "Edit Profile",
                onTap: () => _push(context, FillProfile(isEdit: true)),
              ),
              _item(
                context,
                icon: Icons.favorite_border,
                title: "Favorite",
                onTap: () => _push(context, Favorites()),
              ),
              _item(
                context,
                icon: Icons.notifications_none,
                title: "Notifications",
                onTap: () => _push(context, NotificationsScreen()),
              ),
              _item(
                context,
                icon: Icons.settings_outlined,
                title: "Settings",
                onTap: () => _push(context, SettingsScreen()),
              ),
              _item(
                context,
                icon: Icons.help_outline,
                title: "Help and Support",
                onTap: () => _push(
                  context,
                  InfoPage(
                    title: "Help and Support",
                    body:
                        "Need help? Contact us at support@healthpal.app\n\nWe usually reply within 24 hours.",
                  ),
                ),
              ),
              _item(
                context,
                icon: Icons.logout,
                title: "Log Out",
                onTap: () async {
                  final ok = await ConfirmBottomSheet.show(
                    context: context,
                    title: "Logout",
                    message: "Are you sure you want to log out?",
                    confirmText: "Yes, Logout",
                  );
                  if (!ok) return;
                  await FirebaseAuthService.logout();
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => SignIn()),
                    (route) => false,
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
