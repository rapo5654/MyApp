import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_franchise_provider.dart';
import '../../providers/user_application_provider.dart';
import '../../providers/calculation_provider.dart';
import '../user/franchise_catalog_screen.dart';
import '../user/franchise_detail_screen.dart';
import '../../models/franchise.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  void _loadData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.isAuthenticated) {
        Provider.of<UserFranchiseProvider>(context, listen: false).fetchFavorites();
        Provider.of<UserApplicationProvider>(context, listen: false).fetchApplications();
        Provider.of<CalculationProvider>(context, listen: false).fetchCalculations();
      }
    });
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Выход'),
        content: Text('Вы уверены, что хотите выйти?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<AuthProvider>(context, listen: false).logout();
            },
            child: Text('Выйти'),
          ),
        ],
      ),
    );
  }

  void _navigateToFranchiseDetail(Franchise franchise) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FranchiseDetailScreen(franchise: franchise),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Убрали неиспользуемую переменную authProvider
    final franchiseProvider = Provider.of<UserFranchiseProvider>(context);
    final applicationProvider = Provider.of<UserApplicationProvider>(context);
    final calculationProvider = Provider.of<CalculationProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Профиль'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Выйти',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Избранное'),
            Tab(text: 'Расчеты'),
            Tab(text: 'Заявки'),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await franchiseProvider.fetchFavorites();
          await applicationProvider.fetchApplications();
          await calculationProvider.fetchCalculations();
        },
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildFavoritesTab(franchiseProvider),
            _buildCalculationsTab(calculationProvider),
            _buildApplicationsTab(applicationProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoritesTab(UserFranchiseProvider provider) {
    return Column(
      children: [
        // Информация о пользователе
        _buildUserInfo(),
        
        // Список избранного
        Expanded(
          child: _buildFavoritesList(provider),
        ),
      ],
    );
  }

  Widget _buildUserInfo() {
    final user = Provider.of<AuthProvider>(context).user!;
    
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue.shade50, Colors.purple.shade50],
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.blue,
            child: Text(
              user.name.substring(0, 1).toUpperCase(),
              style: TextStyle(fontSize: 24, color: Colors.white),
            ),
          ),
          SizedBox(height: 16),
          Text(
            user.name,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4),
          Text(
            '@${user.username}',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            user.email,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoritesList(UserFranchiseProvider provider) {
    if (provider.isLoading && provider.favorites.isEmpty) {
      return Center(child: CircularProgressIndicator());
    }

    if (provider.favorites.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Нет избранных франшиз',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Добавляйте франшизы в избранное,\nчтобы не потерять их',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => UserFranchiseCatalogScreen()),
                );
              },
              child: Text('Найти франшизы'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: provider.favorites.length,
      itemBuilder: (context, index) {
        final favorite = provider.favorites[index];
        return Card(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[200],
              ),
              child: favorite.franchise.images.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        favorite.franchise.images.first,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(Icons.business, color: Colors.grey);
                        },
                      ),
                    )
                  : Icon(Icons.business, color: Colors.grey),
            ),
            title: Text(
              favorite.franchise.name,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(favorite.franchise.format),
                SizedBox(height: 4),
                Text(
                  '${favorite.franchise.investment.toStringAsFixed(0)} ₽',
                  style: TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            trailing: IconButton(
              icon: Icon(Icons.favorite, color: Colors.red),
              // ИСПРАВЛЕНИЕ: Добавили второй аргумент
              onPressed: () {
                final authProvider = Provider.of<AuthProvider>(context, listen: false);
                provider.removeFromFavorites(favorite.franchise.id, authProvider.user?.token);
              },
            ),
            onTap: () => _navigateToFranchiseDetail(favorite.franchise),
          ),
        );
      },
    );
  }

  Widget _buildCalculationsTab(CalculationProvider provider) {
    if (provider.isLoading && provider.calculations.isEmpty) {
      return Center(child: CircularProgressIndicator());
    }

    if (provider.calculations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calculate_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Нет сохраненных расчетов',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Создайте свой первый расчет окупаемости',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: provider.calculations.length,
      itemBuilder: (context, index) {
        final calculation = provider.calculations[index];
        return Card(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue.shade100,
              child: Icon(Icons.calculate, color: Colors.blue),
            ),
            title: Text(
              calculation.form.name,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${calculation.createdAt.day}.${calculation.createdAt.month}.${calculation.createdAt.year}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                if (calculation.result != null)
                  Text(
                    calculation.result!,
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                _deleteCalculation(calculation.id, provider);
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildApplicationsTab(UserApplicationProvider provider) {
    if (provider.isLoading && provider.applications.isEmpty) {
      return Center(child: CircularProgressIndicator());
    }

    if (provider.applications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.list_alt_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Нет отправленных заявок',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Подайте заявку на понравившуюся франшизу',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: provider.applications.length,
      itemBuilder: (context, index) {
        final application = provider.applications[index];
        return Card(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: _buildApplicationStatusIcon(application.status),
            title: Text(
              application.franchise.name,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${application.createdAt.day}.${application.createdAt.month}.${application.createdAt.year}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                if (application.message != null)
                  Text(
                    application.message!,
                    style: TextStyle(fontSize: 12),
                  ),
              ],
            ),
            trailing: Chip(
              label: Text(
                application.statusText,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
              backgroundColor: _getStatusColor(application.status),
            ),
          ),
        );
      },
    );
  }

  Widget _buildApplicationStatusIcon(String status) {
    switch (status) {
      case 'PENDING':
        return CircleAvatar(
          backgroundColor: Colors.orange.shade100,
          child: Icon(Icons.pending, color: Colors.orange),
        );
      case 'APPROVED':
        return CircleAvatar(
          backgroundColor: Colors.green.shade100,
          child: Icon(Icons.check, color: Colors.green),
        );
      case 'REJECTED':
        return CircleAvatar(
          backgroundColor: Colors.red.shade100,
          child: Icon(Icons.close, color: Colors.red),
        );
      default:
        return CircleAvatar(
          backgroundColor: Colors.grey.shade100,
          child: Icon(Icons.help, color: Colors.grey),
        );
    }
  }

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

  void _deleteCalculation(int id, CalculationProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Удаление расчета'),
        content: Text('Вы уверены, что хотите удалить этот расчет?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              provider.deleteCalculation(id);
            },
            child: Text('Удалить'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}