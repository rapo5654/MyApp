import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/franchise_provider.dart';
import '../../models/franchise.dart';

class FranchiseCatalogScreen extends StatefulWidget {
  const FranchiseCatalogScreen({super.key});

  @override
  _FranchiseCatalogScreenState createState() => _FranchiseCatalogScreenState();
}

class _FranchiseCatalogScreenState extends State<FranchiseCatalogScreen> {
  @override
  void initState() {
    super.initState();
    _loadFranchises();
  }

  void _loadFranchises() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FranchiseProvider>(context, listen: false).fetchFranchises();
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

  void _navigateToCreateFranchise() {
    Navigator.pushNamed(context, '/moderator/create_franchise');
  }

  void _navigateToApplications() {
    Navigator.pushNamed(context, '/moderator/applications');
  }

  @override
  Widget build(BuildContext context) {
    final franchiseProvider = Provider.of<FranchiseProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Каталог франшиз'),
        actions: [
          IconButton(
            icon: Icon(Icons.list_alt),
            onPressed: _navigateToApplications,
            tooltip: 'Заявки',
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Выйти',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => franchiseProvider.fetchFranchises(),
        child: _buildBody(franchiseProvider),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToCreateFranchise,
        tooltip: 'Добавить франшизу',
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(FranchiseProvider provider) {
    if (provider.isLoading && provider.franchises.isEmpty) {
      return Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.franchises.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Ошибка загрузки данных'),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadFranchises,
              child: Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (provider.franchises.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.business, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Франшизы не найдены',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Нажмите + чтобы добавить первую франшизу',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: provider.franchises.length,
      itemBuilder: (context, index) {
        final franchise = provider.franchises[index];
        return _FranchiseCard(franchise: franchise);
      },
    );
  }
}

class _FranchiseCard extends StatelessWidget {
  final Franchise franchise;

  const _FranchiseCard({required this.franchise});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                    '${franchise.investment.toStringAsFixed(0)} руб.',
                    style: TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.blue,
                ),
              ],
            ),
            if (franchise.description != null) ...[
              SizedBox(height: 8),
              Text(
                franchise.description!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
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
                    label: Text('${franchise.forms!.length} форм'),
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