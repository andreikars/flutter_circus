import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/program.dart';

class EmployeeProgramsScreen extends StatefulWidget {
  const EmployeeProgramsScreen({super.key});

  @override
  State<EmployeeProgramsScreen> createState() => _EmployeeProgramsScreenState();
}

class _EmployeeProgramsScreenState extends State<EmployeeProgramsScreen> {
  final _apiService = ApiService.instance;
  List<Program> _programs = [];
  bool _loading = true;
  String? _error;
  String? _message;
  bool _showForm = false;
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

      final response = await _apiService.createProgram(data);
      if (response.success) {
        setState(() {
          _message = 'Программа успешно создана!';
          _showForm = false;
          _nameController.clear();
          _descriptionController.clear();
          _dateController.clear();
          _timeController.clear();
          _priceController.clear();
          _ticketsController.clear();
        });
        _loadPrograms();
      } else {
        setState(() {
          _error = response.message ?? 'Ошибка создания программы';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Ошибка создания программы';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои программы'),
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
                    child: Text(_showForm ? 'Отмена' : 'Добавить программу'),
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
                                'Новая программа',
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
                              ElevatedButton(
                                onPressed: _handleSubmit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                ),
                                child: const Text('Создать программу'),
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
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.75,
                      ),
                      itemCount: _programs.length,
                      itemBuilder: (context, index) {
                        final program = _programs[index];
                        return Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  program.programName,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                Expanded(
                                  child: Text(
                                    program.description ?? '',
                                    style: TextStyle(color: Colors.grey[600]),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Дата: ${DateFormat('dd.MM.yyyy').format(program.date)}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                Text(
                                  'Время: ${program.programTime} часов',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                Text(
                                  'Цена: ${program.price} руб.',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                Text(
                                  'Доступно: ${program.availableTickets ?? 0}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
    );
  }
}

