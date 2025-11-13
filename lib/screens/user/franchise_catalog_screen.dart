import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_franchise_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/franchise.dart';
import 'franchise_detail_screen.dart';

class UserFranchiseCatalogScreen extends StatefulWidget {
  const UserFranchiseCatalogScreen({super.key});

  @override
  _UserFranchiseCatalogScreenState createState() => _UserFranchiseCatalogScreenState();
}

class _UserFranchiseCatalogScreenState extends State<UserFranchiseCatalogScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _formatFilters = ['Все', 'Кафе', 'Фитнес-центр', 'Магазин', 'Салон красоты'];
  String _selectedFormat = 'Все';
  double _minInvestment = 0;
  double _maxInvestment = 10000000;
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    _loadFranchises();
  }

  void _loadFranchises() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<UserFranchiseProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      provider.fetchFranchises(
        filters: _buildFilters(),
        token: authProvider.user?.token,
      );
    });
  }

  Map<String, dynamic> _buildFilters() {
    final filters = <String, dynamic>{};
    
    if (_searchController.text.isNotEmpty) {
      filters['search'] = _searchController.text;
    }
    
    if (_selectedFormat != 'Все') {
      filters['format'] = _selectedFormat;
    }
    
    filters['minInvestment'] = _minInvestment;
    filters['maxInvestment'] = _maxInvestment;
    
    return filters;
  }

  void _applyFilters() {
    setState(() {
      _showFilters = false;
    });
    _loadFranchises();
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _selectedFormat = 'Все';
      _minInvestment = 0;
      _maxInvestment = 10000000;
    });
    _loadFranchises();
  }

  void _toggleFavorite(int franchiseId, bool isCurrentlyFavorite) async {
    final provider = Provider.of<UserFranchiseProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    try {
      if (isCurrentlyFavorite) {
        await provider.removeFromFavorites(franchiseId, authProvider.user?.token);
      } else {
        await provider.addToFavorites(franchiseId, authProvider.user?.token);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e')),
      );
    }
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
    final franchiseProvider = Provider.of<UserFranchiseProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Каталог франшиз'),
        actions: [
          IconButton(
            icon: Icon(_showFilters ? Icons.filter_list_off : Icons.filter_list),
            onPressed: () {
              setState(() {
                _showFilters = !_showFilters;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Поисковая строка
          Padding(
            padding: EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Поиск франшиз...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _loadFranchises();
                        },
                      )
                    : null,
              ),
              onChanged: (value) => _loadFranchises(),
            ),
          ),

          // Фильтры
          if (_showFilters) _buildFiltersSection(),

          // Список франшиз
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await franchiseProvider.fetchFranchises(
                  filters: _buildFilters(),
                  token: Provider.of<AuthProvider>(context, listen: false).user?.token,
                );
              },
              child: _buildFranchisesList(franchiseProvider),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Column(
        children: [
          // Фильтр по формату
          Row(
            children: [
              Text('Формат:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(width: 16),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  children: _formatFilters.map((format) {
                    final isSelected = _selectedFormat == format;
                    return FilterChip(
                      label: Text(format),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedFormat = selected ? format : 'Все';
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),

          // Фильтр по инвестициям
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Сумма инвестиций: ${_minInvestment.toInt()} - ${_maxInvestment.toInt()} ₽',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              RangeSlider(
                values: RangeValues(_minInvestment, _maxInvestment),
                min: 0,
                max: 10000000,
                divisions: 20,
                labels: RangeLabels(
                  '${_minInvestment.toInt()} ₽',
                  '${_maxInvestment.toInt()} ₽',
                ),
                onChanged: (values) {
                  setState(() {
                    _minInvestment = values.start;
                    _maxInvestment = values.end;
                  });
                },
              ),
            ],
          ),
          SizedBox(height: 16),

          // Кнопки применения фильтров
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _clearFilters,
                  child: Text('Сбросить'),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _applyFilters,
                  child: Text('Применить'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFranchisesList(UserFranchiseProvider provider) {
    if (provider.isLoading && provider.franchises.isEmpty) {
      return Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.franchises.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Ошибка загрузки франшиз',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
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
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Франшизы не найдены',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Попробуйте изменить параметры поиска',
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
        final isFavorite = provider.isFavorite(franchise.id);
        
        return _FranchiseCard(
          franchise: franchise,
          isFavorite: isFavorite,
          onTap: () => _navigateToFranchiseDetail(franchise),
          onFavoriteToggle: () => _toggleFavorite(franchise.id, isFavorite),
        );
      },
    );
  }
}

class _FranchiseCard extends StatelessWidget {
  final Franchise franchise;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  const _FranchiseCard({
    required this.franchise,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Изображение франшизы
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey[200],
                    ),
                    child: franchise.images.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              franchise.images.first,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(Icons.business, color: Colors.grey);
                              },
                            ),
                          )
                        : Icon(Icons.business, color: Colors.grey),
                  ),
                  SizedBox(width: 16),
                  Expanded(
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
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                isFavorite ? Icons.favorite : Icons.favorite_border,
                                color: isFavorite ? Colors.red : Colors.grey,
                              ),
                              onPressed: onFavoriteToggle,
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Text(
                          franchise.format,
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 8),
                        Chip(
                          label: Text(
                            '${franchise.investment.toStringAsFixed(0)} ₽',
                            style: TextStyle(color: Colors.white),
                          ),
                          backgroundColor: Colors.blue,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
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
                  if (franchise.forms != null && franchise.forms!.isNotEmpty)
                    Chip(
                      label: Text(
                        'Калькулятор',
                        style: TextStyle(fontSize: 12),
                      ),
                      backgroundColor: Colors.green[100],
                    ),
                  Chip(
                    label: Text(
                      franchise.conditions.length > 30
                          ? '${franchise.conditions.substring(0, 30)}...'
                          : franchise.conditions,
                      style: TextStyle(fontSize: 12),
                    ),
                    backgroundColor: Colors.orange[100],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}