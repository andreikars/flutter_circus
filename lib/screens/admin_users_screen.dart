import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/user.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _apiService = ApiService.instance;
  List<User> _users = [];
  bool _loading = true;
  String? _error;
  String? _message;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    try {
      final response = await _apiService.getAllUsers();
      if (response.success && response.data != null) {
        setState(() {
          _users = response.data!;
          _loading = false;
        });
      } else {
        setState(() {
          _error = response.message ?? 'Ошибка загрузки пользователей';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Ошибка загрузки пользователей';
        _loading = false;
      });
    }
  }

  Future<void> _handleRoleChange(int userId, String currentRole) async {
    if (currentRole != 'ROLE_CLIENT') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Можно изменить роль только для пользователей с ролью CLIENT')),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Подтверждение'),
        content: const Text('Вы уверены, что хотите изменить роль этого пользователя на EMPLOYEE?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Изменить'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final response = await _apiService.updateUserRole(userId, 'ROLE_EMPLOYEE');
        if (response.success) {
          setState(() {
            _message = 'Роль пользователя успешно изменена!';
          });
          _loadUsers();
        } else {
          setState(() {
            _error = response.message ?? 'Ошибка изменения роли';
          });
        }
      } catch (e) {
        setState(() {
          _error = 'Ошибка изменения роли';
        });
      }
    }
  }

  Future<void> _handleDelete(int userId, String username) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Подтверждение'),
        content: Text('Вы уверены, что хотите удалить пользователя "$username"? Это действие нельзя отменить.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final response = await _apiService.deleteUser(userId);
        if (response.success) {
          setState(() {
            _message = 'Пользователь успешно удален!';
          });
          _loadUsers();
        } else {
          setState(() {
            _error = response.message ?? 'Ошибка удаления пользователя';
          });
        }
      } catch (e) {
        setState(() {
          _error = 'Ошибка удаления пользователя';
        });
      }
    }
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'ROLE_CHIEF':
        return Colors.purple;
      case 'ROLE_EMPLOYEE':
        return Colors.blue;
      case 'ROLE_CLIENT':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getRoleName(String role) {
    switch (role) {
      case 'ROLE_CHIEF':
        return 'Руководитель';
      case 'ROLE_EMPLOYEE':
        return 'Сотрудник';
      case 'ROLE_CLIENT':
        return 'Клиент';
      default:
        return role;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Управление пользователями'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_message != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green.shade300),
                      ),
                      child: Text(
                        _message!,
                        style: TextStyle(color: Colors.green.shade700),
                      ),
                    ),
                  if (_error != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade300),
                      ),
                      child: Text(
                        _error!,
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                    ),
                  if (_users.isEmpty)
                    const Center(child: Text('Пользователи пока не найдены'))
                  else
                    Card(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('ID')),
                            DataColumn(label: Text('Имя пользователя')),
                            DataColumn(label: Text('Роль')),
                            DataColumn(label: Text('Действия')),
                          ],
                          rows: _users.map((user) {
                            return DataRow(
                              cells: [
                                DataCell(Text('${user.userId}')),
                                DataCell(Text(user.username)),
                                DataCell(
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: _getRoleColor(user.role),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      _getRoleName(user.role),
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (user.role == 'ROLE_CLIENT')
                                        TextButton(
                                          onPressed: () => _handleRoleChange(user.userId!, user.role),
                                          child: const Text('Изменить на Сотрудника'),
                                        ),
                                      if (user.role != 'ROLE_CHIEF')
                                        IconButton(
                                          icon: const Icon(Icons.delete, color: Colors.red),
                                          onPressed: () => _handleDelete(user.userId!, user.username),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

