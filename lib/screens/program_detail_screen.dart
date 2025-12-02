import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../models/program.dart';
import 'login_screen.dart';

class ProgramDetailScreen extends StatefulWidget {
  final int programId;

  const ProgramDetailScreen({super.key, required this.programId});

  @override
  State<ProgramDetailScreen> createState() => _ProgramDetailScreenState();
}

class _ProgramDetailScreenState extends State<ProgramDetailScreen> {
  final _apiService = ApiService.instance;
  Program? _program;
  bool _loading = true;
  bool _buying = false;
  String? _error;
  String? _message;

  @override
  void initState() {
    super.initState();
    _loadProgram();
  }

  Future<void> _loadProgram() async {
    try {
      final response = await _apiService.getProgram(widget.programId);
      if (response.success && response.data != null) {
        setState(() {
          _program = response.data;
          _loading = false;
        });
      } else {
        setState(() {
          _error = response.message ?? 'Программа не найдена';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Ошибка загрузки программы';
        _loading = false;
      });
    }
  }

  Future<void> _handleBuyTicket() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isAuthenticated) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }

    setState(() {
      _buying = true;
      _error = null;
      _message = null;
    });

    try {
      final response = await _apiService.buyTicket(widget.programId);
      if (response.success) {
        setState(() {
          _message = 'Билет успешно куплен!';
        });
        _loadProgram();
      } else {
        setState(() {
          _error = response.message ?? 'Ошибка покупки билета';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Ошибка покупки билета';
      });
    } finally {
      setState(() {
        _buying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Детали программы'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null && _program == null
              ? Center(child: Text(_error!))
              : _program == null
                  ? const Center(child: Text('Программа не найдена'))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _program!.programName,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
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
                              if (_program!.description != null) ...[
                                Text(
                                  'Описание:',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[700],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(_program!.description!),
                                const SizedBox(height: 16),
                              ],
                              _buildInfoRow('Дата', DateFormat('dd.MM.yyyy').format(_program!.date)),
                              _buildInfoRow('Время', '${_program!.programTime} часов'),
                              _buildInfoRow('Цена', '${_program!.price} руб.'),
                              _buildInfoRow('Доступно билетов', '${_program!.availableTickets ?? 0}'),
                              const SizedBox(height: 24),
                              if (authProvider.isClient && (_program!.availableTickets ?? 0) > 0)
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: _buying ? null : _handleBuyTicket,
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      backgroundColor: Colors.green,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(25),
                                      ),
                                    ),
                                    child: _buying
                                        ? const CircularProgressIndicator(color: Colors.white)
                                        : const Text(
                                            'Купить билет',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                  ),
                                ),
                              if (!authProvider.isAuthenticated)
                                Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: TextButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                                      );
                                    },
                                    child: const Text('Войдите, чтобы купить билет'),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

