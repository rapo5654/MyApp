import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_franchise_provider.dart';
import '../../providers/user_application_provider.dart';
import '../../models/franchise.dart';
import 'calculation_screen.dart';
import '/providers/auth_provider.dart';

class FranchiseDetailScreen extends StatefulWidget {
  final Franchise franchise;

  const FranchiseDetailScreen({super.key, required this.franchise});

  @override
  State<FranchiseDetailScreen> createState() => _FranchiseDetailScreenState();
}

class _FranchiseDetailScreenState extends State<FranchiseDetailScreen> {
  late bool _isFavorite;
  final PageController _pageController = PageController();
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<UserFranchiseProvider>(context, listen: false);
    _isFavorite = provider.isFavorite(widget.franchise.id);
  }

  void _toggleFavorite() async {
    final provider = Provider.of<UserFranchiseProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    try {
      if (_isFavorite) {
        await provider.removeFromFavorites(widget.franchise.id, authProvider.user?.token);
      } else {
        await provider.addToFavorites(widget.franchise.id, authProvider.user?.token);
      }
      
      if (mounted) {
        setState(() {
          _isFavorite = !_isFavorite;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    }
  }

  void _submitApplication() async {
    final applicationProvider = Provider.of<UserApplicationProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    try {
      await applicationProvider.submitApplication(widget.franchise.id);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Заявка успешно отправлена!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _navigateToCalculation() {
    if (widget.franchise.forms != null && widget.franchise.forms!.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CalculationScreen(
            franchise: widget.franchise,
            form: widget.franchise.forms!.first,
          ),
        ),
      );
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Для этой франшизы пока нет калькулятора')),
        );
      }
    }
  }

  void _showApplicationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Подача заявки'),
        content: Text('Вы уверены, что хотите подать заявку на франшизу "${widget.franchise.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _submitApplication();
            },
            child: Text('Подать заявку'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            flexibleSpace: _buildImageGallery(),
            actions: [
              IconButton(
                icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border),
                onPressed: _toggleFavorite,
                color: _isFavorite ? Colors.red : Colors.white,
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderSection(),
                  SizedBox(height: 24),
                  _buildDescriptionSection(),
                  SizedBox(height: 24),
                  _buildInvestmentSection(),
                  SizedBox(height: 24),
                  _buildConditionsSection(),
                  SizedBox(height: 24),
                  _buildActionButtons(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageGallery() {
    final images = widget.franchise.images.isNotEmpty 
        ? widget.franchise.images 
        : ['https://via.placeholder.com/400x300?text=No+Image'];

    return Stack(
      children: [
        PageView.builder(
          controller: _pageController,
          itemCount: images.length,
          onPageChanged: (index) {
            setState(() {
              _currentImageIndex = index;
            });
          },
          itemBuilder: (context, index) {
            return Image.network(
              images[index],
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[200],
                  child: Icon(Icons.business, size: 100, color: Colors.grey),
                );
              },
            );
          },
        ),
        if (images.length > 1)
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(images.length, (index) {
                return Container(
                  width: 8,
                  height: 8,
                  margin: EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentImageIndex == index 
                        ? Colors.white 
                        : Color(0x80FFFFFF),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.franchise.name,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        Chip(
          label: Text(
            widget.franchise.format,
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.blue,
        ),
      ],
    );
  }

  Widget _buildDescriptionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Описание',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12),
        Text(
          widget.franchise.description ?? 'Описание отсутствует',
          style: TextStyle(fontSize: 16, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildInvestmentSection() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Инвестиции',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.attach_money, color: Colors.blue),
              SizedBox(width: 8),
              Text(
                '${widget.franchise.investment.toStringAsFixed(0)} ₽',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Сумма включает в себя паушальный взнос, оборудование и стартовые затраты',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildConditionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Условия франшизы',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            widget.franchise.conditions,
            style: TextStyle(fontSize: 16, height: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    final hasCalculator = widget.franchise.forms != null && widget.franchise.forms!.isNotEmpty;

    return Column(
      children: [
        if (hasCalculator)
          ElevatedButton.icon(
            onPressed: _navigateToCalculation,
            icon: Icon(Icons.calculate),
            label: Text('Рассчитать окупаемость'),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 50),
            ),
          ),
        SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _showApplicationDialog,
          icon: Icon(Icons.send),
          label: Text('Подать заявку'),
          style: ElevatedButton.styleFrom(
            minimumSize: Size(double.infinity, 50),
            backgroundColor: Colors.green,
          ),
        ),
      ],
    );
  }
}