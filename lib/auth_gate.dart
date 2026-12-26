import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/auth_page.dart';
import 'pages/home_shell_page.dart';
import 'state/auth_state.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = context.select<AuthState, bool>(
      (auth) => auth.isAuthenticated,
    );
    return isAuthenticated ? const HomeShellPage() : const AuthPage();
  }
}
