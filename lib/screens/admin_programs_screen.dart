import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/program.dart';

class AdminProgramsScreen extends StatefulWidget {
  const AdminProgramsScreen({super.key});

  @override
  State<AdminProgramsScreen> createState() => _AdminProgramsScreenState();
}

class _AdminProgramsScreenState extends State<AdminProgramsScreen> {
  final _apiService = ApiService.instance;
  List<Program> _programs = [];
  bool _loading = true;
  String? _error;
  String? _message;
  bool _showForm = false;
  Program? _editingProgram;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  final _priceController = TextEditingController();
  final _ticketsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPrograms();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _priceController.dispose();
    _ticketsController.dispose();
    super.dispose();
  }

  Future<void> _loadPrograms() async {
    try {
      final response = await _apiService.getAllPrograms();
      if (response.success && response.data != null) {
        setState(() {
          _programs = response.data!;
          _loading = false;
        });
      } else {
        setState(() {
          _error = response.message ?? 'Ошибка загрузки программ';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Ошибка загрузки программ';
        _loading = false;
      });
    }
  }

  void _showEditForm(Program? program) {
    setState(() {
      _editingProgram = program;
      _showForm = true;
      if (program != null) {
        _nameController.text = program.programName;
        _descriptionController.text = program.description ?? '';
        _dateController.text = DateFormat('yyyy-MM-dd').format(program.date);
        _timeController.text = program.programTime.toString();
        _priceController.text = program.price.toString();
        _ticketsController.text = program.countOfTickets.toString();
      } else {
        _nameController.clear();
        _descriptionController.clear();
        _dateController.clear();
        _timeController.clear();
        _priceController.clear();
        _ticketsController.clear();
      }
    });
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _error = null;
      _message = null;
    });

    try {
      final data = {
        'programName': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'date': _dateController.text,
        'programTime': double.parse(_timeController.text),
        'price': int.parse(_priceController.text),
        'countOfTickets': int.parse(_ticketsController.text),
        'employeeIds': <int>[],
      };

      if (_editingProgram != null) {
        final response = await _apiService.updateProgram(_editingProgram!.programId!, data);
        if (response.success) {
          setState(() {
            _message = 'Программа успешно обновлена!';
            _showForm = false;
            _editingProgram = null;
          });
          _loadPrograms();
        } else {
          setState(() {
            _error = response.message ?? 'Ошибка обновления программы';
          });
        }
      } else {
        final response = await _apiService.createProgram(data);
        if (response.success) {
          setState(() {
            _message = 'Программа успешно создана!';
            _showForm = false;
          });
          _loadPrograms();
        } else {
          setState(() {
            _error = response.message ?? 'Ошибка создания программы';
          });
        }
      }
    } catch (e) {
      setState(() {
        _error = 'Ошибка сохранения программы';
      });
    }
  }

  Future<void> _handleDelete(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Подтверждение'),
        content: const Text('Вы уверены, что хотите удалить эту программу?'),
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
        final response = await _apiService.deleteProgram(id);
        if (response.success) {
          setState(() {
            _message = 'Программа успешно удалена!';
          });
          _loadPrograms();
        } else {
          setState(() {
            _error = response.message ?? 'Ошибка удаления программы';
          });
        }
      } catch (e) {
        setState(() {
          _error = 'Ошибка удаления программы';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Управление программами'),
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
                    onPressed: () => _showEditForm(null),
                    child: const Text('Добавить программу'),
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
                              Text(
                                _editingProgram != null ? 'Редактировать программу' : 'Новая программа',
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _nameController,
                                decoration: const InputDecoration(
                                  labelText: 'Название программы',
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) => value?.isEmpty ?? true ? 'Обязательное поле' : null,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _descriptionController,
                                decoration: const InputDecoration(
                                  labelText: 'Описание',
                                  border: OutlineInputBorder(),
                                ),
                                maxLines: 3,
                                validator: (value) => value?.isEmpty ?? true ? 'Обязательное поле' : null,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _dateController,
                                decoration: const InputDecoration(
                                  labelText: 'Дата',
                                  border: OutlineInputBorder(),
                                ),
                                readOnly: true,
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime.now().add(const Duration(days: 365)),
                                  );
                                  if (date != null) {
                                    _dateController.text = DateFormat('yyyy-MM-dd').format(date);
                                  }
                                },
                                validator: (value) => value?.isEmpty ?? true ? 'Обязательное поле' : null,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _timeController,
                                decoration: const InputDecoration(
                                  labelText: 'Время (часы)',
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
                              TextFormField(
                                controller: _priceController,
                                decoration: const InputDecoration(
                                  labelText: 'Цена (руб.)',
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
                                controller: _ticketsController,
                                decoration: const InputDecoration(
                                  labelText: 'Количество билетов',
                                  border: OutlineInputBorder(),
                                ),
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  if (value?.isEmpty ?? true) return 'Обязательное поле';
                                  final count = int.tryParse(value!);
                                  if (count == null) return 'Введите число';
                                  if (count < 1 || count > 400) return 'От 1 до 400';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _handleSubmit,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                      ),
                                      child: const Text('Сохранить'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () {
                                        setState(() {
                                          _showForm = false;
                                          _editingProgram = null;
                                        });
                                      },
                                      child: const Text('Отмена'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (_programs.isEmpty)
                    const Center(child: Text('Программы пока не добавлены'))
                  else
                    ..._programs.map((program) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text(program.programName),
                            subtitle: Text(
                              'Дата: ${DateFormat('dd.MM.yyyy').format(program.date)}\n'
                              'Цена: ${program.price} руб.\n'
                              'Билетов: ${program.countOfTickets}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () => _showEditForm(program),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _handleDelete(program.programId!),
                                ),
                              ],
                            ),
                          ),
                        )),
                ],
              ),
            ),
    );
  }
}

