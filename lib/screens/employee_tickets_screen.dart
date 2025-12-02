import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/program.dart';

class EmployeeTicketsScreen extends StatefulWidget {
  const EmployeeTicketsScreen({super.key});

  @override
  State<EmployeeTicketsScreen> createState() => _EmployeeTicketsScreenState();
}

class _EmployeeTicketsScreenState extends State<EmployeeTicketsScreen> {
  final _apiService = ApiService.instance;
  List<Program> _programs = [];
  bool _loading = true;
  String? _error;
  String? _message;
  int? _selectedProgramId;
  final _ticketsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPrograms();
  }

  @override
  void dispose() {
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

  Future<void> _handleAddTickets(int programId) async {
    final count = int.tryParse(_ticketsController.text);
    if (count == null || count <= 0) {
      setState(() {
        _error = 'Введите корректное количество билетов';
      });
      return;
    }

    setState(() {
      _error = null;
      _message = null;
    });

    try {
      final response = await _apiService.addTickets(programId, count);
      if (response.success) {
        setState(() {
          _message = response.message ?? 'Билеты успешно добавлены!';
          _selectedProgramId = null;
          _ticketsController.clear();
        });
        _loadPrograms();
      } else {
        setState(() {
          _error = response.message ?? 'Ошибка добавления билетов';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Ошибка добавления билетов';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Добавление билетов к программам'),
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
                        childAspectRatio: 0.8,
                      ),
                      itemCount: _programs.length,
                      itemBuilder: (context, index) {
                        final program = _programs[index];
                        final isSelected = _selectedProgramId == program.programId;
                        final isMaxReached = program.countOfTickets >= 400;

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
                                Text(
                                  program.description ?? '',
                                  style: TextStyle(color: Colors.grey[600]),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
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
                                Text(
                                  'Всего: ${program.countOfTickets}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                const SizedBox(height: 8),
                                if (isSelected) ...[
                                  TextFormField(
                                    controller: _ticketsController,
                                    decoration: InputDecoration(
                                      labelText: 'Количество билетов',
                                      hintText: 'Максимум: ${400 - program.countOfTickets}',
                                      border: const OutlineInputBorder(),
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () => _handleAddTickets(program.programId!),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green,
                                          ),
                                          child: const Text('Добавить'),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () {
                                            setState(() {
                                              _selectedProgramId = null;
                                              _ticketsController.clear();
                                            });
                                          },
                                          child: const Text('Отмена'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ] else
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: isMaxReached
                                          ? null
                                          : () {
                                              setState(() {
                                                _selectedProgramId = program.programId;
                                              });
                                            },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF667eea),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(25),
                                        ),
                                      ),
                                      child: Text(isMaxReached ? 'Максимум (400)' : 'Добавить билеты'),
                                    ),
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

