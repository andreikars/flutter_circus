import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/programs_screen.dart';
import 'screens/program_detail_screen.dart';
import 'screens/my_tickets_screen.dart';
import 'screens/admin_programs_screen.dart';
import 'screens/admin_employees_screen.dart';
import 'screens/admin_users_screen.dart';
import 'screens/employee_programs_screen.dart';
import 'screens/employee_tickets_screen.dart';
import 'widgets/protected_route.dart';
import 'widgets/auth_wrapper.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: MaterialApp(
        title: 'Цирк',
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        routes: {
          '/': (context) => const AuthWrapper(),
          '/login': (context) => const LoginScreen(),
          '/register/client': (context) => const RegisterScreen(type: 'client'),
          '/register/employee': (context) => const RegisterScreen(type: 'employee'),
          '/programs': (context) => const ProgramsScreen(),
          '/tickets': (context) => const ProtectedRoute(child: MyTicketsScreen()),
          '/admin/programs': (context) => const ProtectedRoute(child: AdminProgramsScreen()),
          '/admin/employees': (context) => const ProtectedRoute(child: AdminEmployeesScreen()),
          '/admin/users': (context) => const ProtectedRoute(child: AdminUsersScreen()),
          '/employee/programs': (context) => const ProtectedRoute(child: EmployeeProgramsScreen()),
          '/employee/tickets': (context) => const ProtectedRoute(child: EmployeeTicketsScreen()),
        },
        onGenerateRoute: (settings) {
          if (settings.name?.startsWith('/programs/') ?? false) {
            final idStr = settings.name!.split('/').last;
            final id = int.tryParse(idStr);
            if (id != null) {
              return MaterialPageRoute(
                builder: (_) => ProgramDetailScreen(programId: id),
              );
            }
          }
          return null;
        },
      ),
    );
  }
}
