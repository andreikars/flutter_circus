import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class CustomBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    if (!authProvider.isAuthenticated) {
      return const SizedBox.shrink();
    }

    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: onTap,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF667eea),
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 12,
          ),
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Главная',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.event_rounded),
              activeIcon: Icon(Icons.event_rounded),
              label: 'Программы',
            ),
            if (authProvider.isClient)
              const BottomNavigationBarItem(
                icon: Icon(Icons.confirmation_number_rounded),
                activeIcon: Icon(Icons.confirmation_number_rounded),
                label: 'Билеты',
              ),
            if (authProvider.isChief) ...[
              const BottomNavigationBarItem(
                icon: Icon(Icons.admin_panel_settings_rounded),
                activeIcon: Icon(Icons.admin_panel_settings_rounded),
                label: 'Админ',
              ),
            ] else if (authProvider.isEmployee) ...[
              const BottomNavigationBarItem(
                icon: Icon(Icons.work_rounded),
                activeIcon: Icon(Icons.work_rounded),
                label: 'Работа',
              ),
            ],
          ],
        ),
      ),
    );
  }
}
