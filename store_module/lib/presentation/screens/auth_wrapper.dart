
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'admin_dashboard.dart';

class AuthWrapper extends StatelessWidget {
  final String expectedRole;
  const AuthWrapper({super.key, required this.expectedRole});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    
    if (authProvider.isLoggedIn) {
      return const AdminDashboard();
    } else {
      return LoginScreen(expectedRole: expectedRole);
    }
  }
}
