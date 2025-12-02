import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/employee.dart';

class AdminEmployeesScreen extends StatefulWidget {
  const AdminEmployeesScreen({super.key});

  @override
  State<AdminEmployeesScreen> createState() => _AdminEmployeesScreenState();
}

class _AdminEmployeesScreenState extends State<AdminEmployeesScreen> {
  final _apiService = ApiService.instance;
  List<Employee> _employees = [];
  bool _loading = true;
  String? _error;
  String? _message;
  bool _showForm = false;
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _professionController = TextEditingController();
  final _experienceController = TextEditingController();
  final _salaryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _professionController.dispose();
    _experienceController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  Future<void> _loadEmployees() async {
    try {
      final response = await _apiService.getAllEmployees();
      if (response.success && response.data != null) {
        setState(() {
          _employees = response.data!;
          _loading = false;
        });
      } else {
        setState(() {
          _error = response.message ?? 'Ошибка загрузки сотрудников';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Ошибка загрузки сотрудников';
        _loading = false;
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _error = null;
      _message = null;
    });

    try {
      final data = {
        'username': _usernameController.text.trim(),
        'password': _passwordController.text,
        'phoneNumber': _phoneController.text.trim(),
        'experience': int.parse(_experienceController.text),
        'salary': double.parse(_salaryController.text),
        'profession': _professionController.text.trim(),
      };

      final response = await _apiService.registerEmployee(data);
      if (response.success) {
        setState(() {
          _message = 'Сотрудник успешно добавлен!';
          _showForm = false;
          _usernameController.clear();
          _passwordController.clear();
          _phoneController.clear();
          _professionController.clear();
          _experienceController.clear();
          _salaryController.clear();
        });
        _loadEmployees();
      } else {
        setState(() {
          _error = response.message ?? 'Ошибка добавления сотрудника';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Ошибка добавления сотрудника';
      });
    }
  }

  Future<void> _handleDelete(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Подтверждение'),
        content: const Text('Вы уверены, что хотите удалить этого сотрудника?'),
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
        final response = await _apiService.deleteEmployee(id);
        if (response.success) {
          setState(() {
            _message = 'Сотрудник успешно удален!';
          });
          _loadEmployees();
        } else {
          setState(() {
            _error = response.message ?? 'Ошибка удаления сотрудника';
          });
        }
      } catch (e) {
        setState(() {
          _error = 'Ошибка удаления сотрудника';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Управление сотрудниками'),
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
                  ElevatedButton(
                    onPressed: () => setState(() => _showForm = !_showForm),
                    child: Text(_showForm ? 'Отмена' : 'Добавить сотрудника'),
                  ),
                  if (_showForm) ...[
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'Новый сотрудник',
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _usernameController,
                                decoration: const InputDecoration(
                                  labelText: 'Имя пользователя',
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) => value?.isEmpty ?? true ? 'Обязательное поле' : null,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _passwordController,
                                decoration: const InputDecoration(
                                  labelText: 'Пароль',
                                  border: OutlineInputBorder(),
                                ),
                                obscureText: true,
                                validator: (value) => value?.isEmpty ?? true ? 'Обязательное поле' : null,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _phoneController,
                                decoration: const InputDecoration(
                                  labelText: 'Номер телефона',
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) => value?.isEmpty ?? true ? 'Обязательное поле' : null,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _professionController,
                                decoration: const InputDecoration(
                                  labelText: 'Профессия',
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) => value?.isEmpty ?? true ? 'Обязательное поле' : null,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _experienceController,
                                decoration: const InputDecoration(
                                  labelText: 'Опыт работы (лет)',
                                  border: OutlineInputBorder(),
                                ),
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  if (value?.isEmpty ?? true) return 'Обязательное поле';
                                  if (int.tryParse(value!) == null) return 'Введите число';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _salaryController,
                                decoration: const InputDecoration(
                                  labelText: 'Зарплата (руб.)',
                                  border: OutlineInputBorder(),
                                ),
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  if (value?.isEmpty ?? true) return 'Обязательное поле';
                                  if (double.tryParse(value!) == null) return 'Введите число';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _handleSubmit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                ),
                                child: const Text('Добавить сотрудника'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (_employees.isEmpty)
                    const Center(child: Text('Сотрудники пока не добавлены'))
                  else
                    Card(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('ID')),
                            DataColumn(label: Text('Имя')),
                            DataColumn(label: Text('Телефон')),
                            DataColumn(label: Text('Профессия')),
                            DataColumn(label: Text('Опыт')),
                            DataColumn(label: Text('Зарплата')),
                            DataColumn(label: Text('Действия')),
                          ],
                          rows: _employees.map((employee) {
                            return DataRow(
                              cells: [
                                DataCell(Text('${employee.employeeId}')),
                                DataCell(Text(employee.name)),
                                DataCell(Text(employee.phoneNumber)),
                                DataCell(Text(employee.employeeProfession)),
                                DataCell(Text('${employee.employeeExperience} лет')),
                                DataCell(Text('${employee.employeeSalary} руб.')),
                                DataCell(
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _handleDelete(employee.employeeId!),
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

