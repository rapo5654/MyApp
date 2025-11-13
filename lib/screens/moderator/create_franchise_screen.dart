import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../providers/franchise_provider.dart';
import '../../models/franchise.dart';
// Удален неиспользуемый импорт

class CreateFranchiseScreen extends StatefulWidget {
  const CreateFranchiseScreen({super.key});

  @override
  CreateFranchiseScreenState createState() => CreateFranchiseScreenState(); // Сделали публичным
}

class CreateFranchiseScreenState extends State<CreateFranchiseScreen> { // Сделали публичным
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _investmentController = TextEditingController();
  final _formatController = TextEditingController();
  final _conditionsController = TextEditingController();

  final List<File> _selectedImages = [];
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false; // Убрали nullable тип

  Future<void> _pickImages() async {
    try {
      final List<XFile>? images = await _picker.pickMultiImage(
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (images != null) {
        setState(() {
          _selectedImages.addAll(images.map((xfile) => File(xfile.path)).toList());
        });
      }
    } catch (e) {
      _showError('Ошибка выбора изображений: $e');
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _createFranchise() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // В реальном приложении здесь будет загрузка изображений на сервер
      // Пока используем заглушки
      List<String> imageUrls = _selectedImages
          .map((image) => 'https://example.com/images/${image.path.split('/').last}')
          .toList();

      final franchise = Franchise(
        id: 0,
        name: _nameController.text,
        description: _descriptionController.text.isNotEmpty 
            ? _descriptionController.text 
            : null,
        images: imageUrls,
        investment: double.parse(_investmentController.text),
        format: _formatController.text,
        conditions: _conditionsController.text,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await Provider.of<FranchiseProvider>(context, listen: false)
          .createFranchise(franchise);

      // После создания франшизы показываем успешное сообщение
      _showSuccess('Франшиза успешно создана!');
      
      // Закрываем экран и возвращаемся назад
      Navigator.pop(context);
    } catch (e) {
      _showError('Ошибка создания франшизы: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  // Удален метод _navigateToCreateForm, так как CreateFormScreen не определен

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Создание франшизы'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Создание франшизы'),
                  content: const Text(
                    'Заполните основную информацию о франшизе. '
                    'После сохранения вы сможете создать форму расчета.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Понятно'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBasicInfoSection(),
                    const SizedBox(height: 24),
                    _buildImagesSection(),
                    const SizedBox(height: 24),
                    _buildActionButtons(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Основная информация',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Название франшизы *',
            border: OutlineInputBorder(),
            hintText: 'Например: Кофейня "Coffee Time"',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Введите название франшизы';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _descriptionController,
          decoration: const InputDecoration(
            labelText: 'Описание франшизы',
            border: OutlineInputBorder(),
            hintText: 'Подробное описание франшизы...',
          ),
          maxLines: 4,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _investmentController,
          decoration: const InputDecoration(
            labelText: 'Сумма инвестиций *',
            border: OutlineInputBorder(),
            prefixText: '₽ ',
            hintText: '1500000',
          ),
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Введите сумму инвестиций';
            }
            if (double.tryParse(value) == null) {
              return 'Введите корректную сумму';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _formatController,
          decoration: const InputDecoration(
            labelText: 'Формат точки *',
            border: OutlineInputBorder(),
            hintText: 'Например: Кафе, Фитнес-центр, Магазин',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Введите формат точки';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _conditionsController,
          decoration: const InputDecoration(
            labelText: 'Условия франшизы *',
            border: OutlineInputBorder(),
            hintText: 'Требования к партнеру, условия сотрудничества...',
          ),
          maxLines: 3,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Введите условия франшизы';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildImagesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Изображения франшизы',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Добавьте фотографии франшизы (максимум 10)',
          style: TextStyle(color: Colors.grey[600]),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ..._selectedImages.asMap().entries.map((entry) {
              final index = entry.key;
              final image = entry.value;
              return Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        image,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => _removeImage(index),
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
            if (_selectedImages.length < 10)
              GestureDetector(
                onTap: _pickImages,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.grey[300]!,
                      style: BorderStyle.solid, // Заменили dashed на solid
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_photo_alternate, color: Colors.grey),
                      const SizedBox(height: 8),
                      const Text(
                        'Добавить',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Отмена'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _createFranchise,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Создать франшизу'),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _investmentController.dispose();
    _formatController.dispose();
    _conditionsController.dispose();
    super.dispose();
  }
}