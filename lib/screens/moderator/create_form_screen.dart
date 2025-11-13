import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/application_provider.dart';
import '../../providers/auth_provider.dart'; // Добавляем импорт AuthProvider
import '../../models/application.dart';

class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  _ApplicationsScreenState createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  final List<String> _statusFilters = ['Все', 'PENDING', 'APPROVED', 'REJECTED'];
  String _selectedFilter = 'Все';

  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  void _loadApplications() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ApplicationProvider>(context, listen: false).fetchApplications();
    });
  }

  List<FranchiseApplication> _getFilteredApplications(List<FranchiseApplication> applications) {
    if (_selectedFilter == 'Все') {
      return applications;
    }
    return applications.where((app) => app.status == _selectedFilter).toList();
  }

  void _showApplicationDetails(FranchiseApplication application) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Детали заявки'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailItem('Франшиза:', application.franchise.name),
              _buildDetailItem('Пользователь:', application.user.name),
              _buildDetailItem('Email:', application.user.email),
              _buildDetailItem('Статус:', application.statusText),
              _buildDetailItem(
                'Дата подачи:',
                '${application.createdAt.day}.${application.createdAt.month}.${application.createdAt.year}',
              ),
              if (application.message != null) ...[
                const SizedBox(height: 8),
                const Text(
                  'Сообщение:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(application.message!),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _updateApplicationStatus(FranchiseApplication application, String status) async {
    try {
      String? message;
      if (status == 'REJECTED') {
        message = await _showReasonDialog();
        if (message == null) return; // Пользователь отменил ввод
      }

      // Получаем ID текущего пользователя из AuthProvider
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final int updatedBy = authProvider.user?.id ?? 1; // Запасное значение, если user null

      // Сохраняем контекст до асинхронной операции
      final applicationProvider = Provider.of<ApplicationProvider>(context, listen: false);
      
      await applicationProvider.updateApplicationStatus(
        application.id, 
        status, 
        message,
        updatedBy, // Добавляем недостающий параметр
      );

      // Проверяем mounted перед использованием контекста
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Статус заявки обновлен'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      // Проверяем mounted перед использованием контекста
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка обновления заявки: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<String?> _showReasonDialog() async {
    final TextEditingController controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Причина отклонения'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Укажите причину отклонения заявки...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                Navigator.pop(context, controller.text);
              }
            },
            child: const Text('Подтвердить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final applicationProvider = Provider.of<ApplicationProvider>(context);
    final filteredApplications = _getFilteredApplications(applicationProvider.applications);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Заявки на покупку'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadApplications,
            tooltip: 'Обновить',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => applicationProvider.fetchApplications(),
              child: _buildBody(applicationProvider, filteredApplications),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        spacing: 8,
        children: _statusFilters.map((filter) {
          final isSelected = _selectedFilter == filter;
          return FilterChip(
            label: Text(_getFilterText(filter)),
            selected: isSelected,
            onSelected: (selected) {
              setState(() {
                _selectedFilter = selected ? filter : 'Все';
              });
            },
            backgroundColor: isSelected ? Colors.blue[100] : null,
          );
        }).toList(),
      ),
    );
  }

  String _getFilterText(String filter) {
    switch (filter) {
      case 'Все':
        return 'Все заявки';
      case 'PENDING':
        return 'На рассмотрении';
      case 'APPROVED':
        return 'Одобренные';
      case 'REJECTED':
        return 'Отклоненные';
      default:
        return filter;
    }
  }

  Widget _buildBody(ApplicationProvider provider, List<FranchiseApplication> applications) {
    if (provider.isLoading && provider.applications.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.applications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Ошибка загрузки заявок',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadApplications,
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (applications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.list_alt, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              _selectedFilter == 'Все' 
                  ? 'Заявки не найдены'
                  : 'Заявки с статусом "${_getFilterText(_selectedFilter)}" не найдены',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: applications.length,
      itemBuilder: (context, index) {
        final application = applications[index];
        return ApplicationCard(
          application: application,
          onUpdateStatus: _updateApplicationStatus,
          onShowDetails: _showApplicationDetails,
        );
      },
    );
  }
}

// Делаем класс публичным, убирая подчеркивание
class ApplicationCard extends StatelessWidget {
  final FranchiseApplication application;
  final Function(FranchiseApplication, String) onUpdateStatus;
  final Function(FranchiseApplication) onShowDetails;

  const ApplicationCard({
    required this.application,
    required this.onUpdateStatus,
    required this.onShowDetails,
  });

  Color _getStatusColor(String status) {
    switch (status) {
      case 'PENDING':
        return Colors.orange;
      case 'APPROVED':
        return Colors.green;
      case 'REJECTED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    application.franchise.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    application.statusText,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: _getStatusColor(application.status),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.person, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    application.user.name,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.email, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    application.user.email,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  '${application.createdAt.day}.${application.createdAt.month}.${application.createdAt.year}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
            if (application.message != null) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  application.message!,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (application.status == 'PENDING') ...[
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => onUpdateStatus(application, 'APPROVED'),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Одобрить'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => onUpdateStatus(application, 'REJECTED'),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Отклонить'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => onShowDetails(application),
                child: const Text('Подробнее'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}