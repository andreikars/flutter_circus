import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/login_screen.dart';
import '../screens/main_navigation_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    // Показываем индикатор загрузки во время проверки аутентификации
    if (authProvider.loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Если не аутентифицирован, показываем страницу входа
    if (!authProvider.isAuthenticated) {
      return const LoginScreen();
    }

    // Если аутентифицирован, показываем главный экран навигации
    return const MainNavigationScreen();
  }
}

