import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_franchise_provider.dart';
import '../../providers/user_application_provider.dart';
import '../../providers/calculation_provider.dart';
import '../user/franchise_catalog_screen.dart';
import '../user/profile_screen.dart';
import '../../models/user.dart';
import '../../models/franchise.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  _UserHomeScreenState createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.isAuthenticated) {
        Provider.of<UserFranchiseProvider>(context, listen: false)
            .fetchRecommendedFranchises();
        Provider.of<UserApplicationProvider>(context, listen: false)
            .fetchApplications();
        Provider.of<CalculationProvider>(context, listen: false)
            .fetchCalculations();
      }
    });
  }

  void _navigateToCatalog() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => UserFranchiseCatalogScreen()),
    );
  }

  void _navigateToProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ProfileScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final franchiseProvider = Provider.of<UserFranchiseProvider>(context);
    final applicationProvider = Provider.of<UserApplicationProvider>(context);
    final calculationProvider = Provider.of<CalculationProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Главная'),
        actions: [
          IconButton(
            icon: Icon(Icons.person),
            onPressed: _navigateToProfile,
            tooltip: 'Профиль',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await franchiseProvider.fetchRecommendedFranchises();
          await applicationProvider.fetchApplications();
          await calculationProvider.fetchCalculations();
        },
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeSection(authProvider.user!),
              SizedBox(height: 24),
              _buildRecommendedSection(franchiseProvider),
              SizedBox(height: 24),
              _buildApplicationStatusSection(applicationProvider),
              SizedBox(height: 24),
              _buildLastCalculationSection(calculationProvider),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToCatalog,
        tooltip: 'Найти франшизы',
        child: Icon(Icons.search),
      ),
    );
  }

  Widget _buildWelcomeSection(User user) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue.shade50, Colors.purple.shade50],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Добро пожаловать,',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 4),
          Text(
            user.name,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          SizedBox(height: 8),
          Text(
            '@${user.username}',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 16),
          Text(
            'Начните свой бизнес с проверенной франшизы',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendedSection(UserFranchiseProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Рекомендуемые франшизы',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Spacer(),
            TextButton(
              onPressed: _navigateToCatalog,
              child: Text('Все франшизы'),
            ),
          ],
        ),
        SizedBox(height: 16),
        if (provider.isLoading && provider.recommendedFranchises.isEmpty)
          Center(child: CircularProgressIndicator()),
        if (provider.error != null && provider.recommendedFranchises.isEmpty)
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Icon(Icons.error_outline, size: 48, color: Colors.grey),
                SizedBox(height: 8),
                Text('Ошибка загрузки данных'),
                SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => provider.fetchRecommendedFranchises(),
                  child: Text('Повторить'),
                ),
              ],
            ),
          ),
        if (provider.recommendedFranchises.isEmpty && !provider.isLoading)
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Icon(Icons.business, size: 48, color: Colors.grey),
                SizedBox(height: 8),
                Text('Рекомендуемые франшизы появятся здесь'),
              ],
            ),
          ),
        ...provider.recommendedFranchises.take(3).map((franchise) => 
          _FranchiseCard(franchise: franchise)
        ),
      ],
    );
  }

  Widget _buildApplicationStatusSection(UserApplicationProvider provider) {
    final pendingApplications = provider.applications
        .where((app) => app.status == 'PENDING')
        .toList();

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.list_alt, color: Colors.blue),
              SizedBox(width: 8),
              Text(
                'Статус заявок',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade800,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          if (pendingApplications.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'У вас ${pendingApplications.length} заявок на рассмотрении',
                  style: TextStyle(fontSize: 14),
                ),
                SizedBox(height: 8),
                ...pendingApplications.take(2).map((application) => 
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.orange.shade100,
                      child: Icon(Icons.pending, color: Colors.orange),
                    ),
                    title: Text(application.franchise.name),
                    subtitle: Text('На рассмотрении'),
                    trailing: Chip(
                      label: Text('Ожидание'),
                      backgroundColor: Colors.orange.shade100,
                    ),
                  )
                ),
              ],
            )
          else
            Column(
              children: [
                Icon(Icons.check_circle, size: 48, color: Colors.green),
                SizedBox(height: 8),
                Text(
                  'Все заявки обработаны',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  'У вас нет заявок на рассмотрении',
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildLastCalculationSection(CalculationProvider provider) {
    final lastCalculation = provider.calculations.isNotEmpty 
        ? provider.calculations.first 
        : null;

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calculate, color: Colors.green),
              SizedBox(width: 8),
              Text(
                'Последний расчет',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade800,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          if (lastCalculation != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lastCalculation.form.name,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  'Рассчитано: ${lastCalculation.createdAt.day}.${lastCalculation.createdAt.month}.${lastCalculation.createdAt.year}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                SizedBox(height: 8),
                if (lastCalculation.result != null)
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      lastCalculation.result!,
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
              ],
            )
          else
            Column(
              children: [
                Icon(Icons.calculate_outlined, size: 48, color: Colors.grey),
                SizedBox(height: 8),
                Text(
                  'Расчеты не найдены',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  'Создайте свой первый расчет',
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _FranchiseCard extends StatelessWidget {
  final Franchise franchise;

  const _FranchiseCard({required this.franchise});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    franchise.name,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    '${franchise.investment.toStringAsFixed(0)} ₽',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: Colors.blue,
                ),
              ],
            ),
            SizedBox(height: 8),
            if (franchise.description != null)
              Text(
                franchise.description!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey[600]),
              ),
            SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                Chip(
                  label: Text(franchise.format),
                  backgroundColor: Colors.grey[200],
                ),
                if (franchise.forms != null && franchise.forms!.isNotEmpty)
                  Chip(
                    label: Text('Есть калькулятор'),
                    backgroundColor: Colors.green[100],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}