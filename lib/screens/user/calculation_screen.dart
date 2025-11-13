import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/franchise.dart';
import '../../models/franchise_form.dart';
import '../../models/calculation.dart';
import '../../providers/calculation_provider.dart';
import '../../providers/auth_provider.dart';

class CalculationScreen extends StatefulWidget {
  final Franchise franchise;
  final FranchiseForm form;

  const CalculationScreen({
    super.key,
    required this.franchise,
    required this.form,
  });

  @override
  State<CalculationScreen> createState() => _CalculationScreenState(); // Исправлено на public тип
}

class _CalculationScreenState extends State<CalculationScreen> {
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, FocusNode> _focusNodes = {};
  final _formKey = GlobalKey<FormState>();
  
  double? _result;
  bool _isCalculating = false;
  bool _isSaved = false;

  @override
  void initState() {
    super.initState();
    // Инициализируем контроллеры и фокус-ноды для каждого поля формы
    for (final field in widget.form.fields) {
      _controllers[field.name] = TextEditingController();
      _focusNodes[field.name] = FocusNode();
    }
  }

  @override
  void dispose() {
    // Очищаем контроллеры и фокус-ноды
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes.values) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _calculate() {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isCalculating = true;
    });

    // Имитация расчета - в реальном приложении здесь будет вызов API
    Future.delayed(Duration(milliseconds: 1000), () {
      try {
        double totalInvestment = 0;
        double monthlyExpenses = 0;
        double monthlyRevenue = 0;

        // Собираем данные из полей
        for (final field in widget.form.fields) {
          final value = double.tryParse(_controllers[field.name]!.text) ?? 0;
          
          if (field.name.toLowerCase().contains('инвестиц') || 
              field.name.toLowerCase().contains('вложен')) {
            totalInvestment += value;
          } else if (field.name.toLowerCase().contains('аренд') ||
                     field.name.toLowerCase().contains('зарплат') ||
                     field.name.toLowerCase().contains('расход')) {
            monthlyExpenses += value;
          } else if (field.name.toLowerCase().contains('доход') ||
                     field.name.toLowerCase().contains('выручк') ||
                     field.name.toLowerCase().contains('результат')) {
            monthlyRevenue += value;
          }
        }

        // Базовая формула расчета окупаемости
        final monthlyProfit = monthlyRevenue - monthlyExpenses;
        final paybackMonths = monthlyProfit > 0 ? totalInvestment / monthlyProfit : 0.0; // Исправлено: 0 -> 0.0
        final annualProfit = monthlyProfit * 12;
        final roi = totalInvestment > 0 ? (annualProfit / totalInvestment) * 100 : 0.0;

        setState(() {
          _result = paybackMonths;
          _isCalculating = false;
        });

        // Показываем подробные результаты
        _showCalculationResults(
          totalInvestment: totalInvestment,
          monthlyExpenses: monthlyExpenses,
          monthlyRevenue: monthlyRevenue,
          monthlyProfit: monthlyProfit,
          paybackMonths: paybackMonths,
          annualProfit: annualProfit,
          roi: roi,
        );
      } catch (e) {
        setState(() {
          _isCalculating = false;
        });
        _showError('Ошибка расчета: $e');
      }
    });
  }

  void _showCalculationResults({
    required double totalInvestment,
    required double monthlyExpenses,
    required double monthlyRevenue,
    required double monthlyProfit,
    required double paybackMonths,
    required double annualProfit,
    required double roi,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Результаты расчета'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildResultItem('Общие инвестиции', '${totalInvestment.toStringAsFixed(0)} ₽'),
              _buildResultItem('Ежемесячные расходы', '${monthlyExpenses.toStringAsFixed(0)} ₽'),
              _buildResultItem('Ежемесячный доход', '${monthlyRevenue.toStringAsFixed(0)} ₽'),
              _buildResultItem('Ежемесячная прибыль', '${monthlyProfit.toStringAsFixed(0)} ₽',
                  color: monthlyProfit >= 0 ? Colors.green : Colors.red),
              _buildResultItem('Годовая прибыль', '${annualProfit.toStringAsFixed(0)} ₽',
                  color: annualProfit >= 0 ? Colors.green : Colors.red),
              _buildResultItem('ROI (годовой)', '${roi.toStringAsFixed(1)} %',
                  color: roi >= 0 ? Colors.green : Colors.red),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Text(
                      'Окупаемость',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade800,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      paybackMonths.isInfinite || paybackMonths <= 0 
                          ? 'Не окупится'
                          : '${paybackMonths.toStringAsFixed(1)} месяцев',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: paybackMonths.isInfinite || paybackMonths <= 0 
                            ? Colors.red 
                            : Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Закрыть'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _saveCalculation(
                totalInvestment: totalInvestment,
                monthlyExpenses: monthlyExpenses,
                monthlyRevenue: monthlyRevenue,
                monthlyProfit: monthlyProfit,
                paybackMonths: paybackMonths,
                annualProfit: annualProfit,
                roi: roi,
              );
            },
            child: Text('Сохранить расчет'),
          ),
        ],
      ),
    );
  }

  Widget _buildResultItem(String label, String value, {Color? color}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _saveCalculation({
    required double totalInvestment,
    required double monthlyExpenses,
    required double monthlyRevenue,
    required double monthlyProfit,
    required double paybackMonths,
    required double annualProfit,
    required double roi,
  }) async {
    final calculationProvider = Provider.of<CalculationProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Формируем данные для сохранения
    final data = <String, dynamic>{};
    for (final field in widget.form.fields) {
      data[field.name] = _controllers[field.name]!.text;
    }

    final result = paybackMonths.isInfinite || paybackMonths <= 0 
        ? 'Не окупится'
        : 'Окупаемость: ${paybackMonths.toStringAsFixed(1)} месяцев\n'
          'ROI: ${roi.toStringAsFixed(1)}%\n'
          'Годовая прибыль: ${annualProfit.toStringAsFixed(0)} ₽';

    try {
      final calculation = CalculationHistory(
        id: 0,
        userId: authProvider.user!.id,
        formId: widget.form.id,
        data: data,
        result: result,
        createdAt: DateTime.now(),
        form: widget.form,
      );

      await calculationProvider.saveCalculation(
        calculation,
        token: authProvider.user?.token,
      );

      setState(() {
        _isSaved = true;
      });

      _showSuccess('Расчет успешно сохранен!');
    } catch (e) {
      _showError('Ошибка сохранения: $e');
    }
  }

  void _exportResults() {
    if (_result == null) {
      _showError('Сначала выполните расчет');
      return;
    }

    // В реальном приложении здесь будет экспорт в Excel/PDF
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Экспорт результатов'),
        content: Text('Результаты расчета будут экспортированы в файл. В реальном приложении здесь будет выбор формата и сохранение файла.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSuccess('Экспорт запущен (демо)');
            },
            child: Text('Экспортировать'),
          ),
        ],
      ),
    );
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    for (final controller in _controllers.values) {
      controller.clear();
    }
    setState(() {
      _result = null;
      _isSaved = false;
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

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _fillExampleData() {
    // Заполняем форму примерными данными для демонстрации
    final exampleData = {
      'Сумма инвестиций': '1500000',
      'Ежемесячная аренда': '50000',
      'Заработная плата сотрудников': '120000',
      'Стоимость сырья': '80000',
      'Ежемесячный доход': '300000',
    };

    for (final field in widget.form.fields) {
      if (exampleData.containsKey(field.name)) {
        _controllers[field.name]!.text = exampleData[field.name]!;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Калькулятор окупаемости'),
        actions: [
          if (_result != null)
            IconButton(
              icon: Icon(Icons.save_alt),
              onPressed: _exportResults,
              tooltip: 'Экспорт результатов',
            ),
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _resetForm,
            tooltip: 'Сбросить форму',
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Заголовок
              _buildHeaderSection(),
              SizedBox(height: 24),

              // Поля формы
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildFormFields(),
                      SizedBox(height: 24),
                      
                      // Кнопки действий
                      _buildActionButtons(),
                      SizedBox(height: 24),

                      // Результат
                      if (_result != null) _buildResultSection(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.franchise.name,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        Text(
          widget.form.name,
          style: TextStyle(
            fontSize: 18,
            color: Colors.grey[600],
          ),
        ),
        SizedBox(height: 16),
        Card(
          color: Colors.blue.shade50,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Заполните все поля для расчета окупаемости франшизы',
                    style: TextStyle(color: Colors.blue.shade800),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Параметры расчета',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 16),
        ...widget.form.fields.map((field) => _buildFormField(field)), // Убрали .toList()
      ],
    );
  }

  Widget _buildFormField(dynamic field) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: _controllers[field.name],
        focusNode: _focusNodes[field.name],
        decoration: InputDecoration(
          labelText: field.name,
          border: OutlineInputBorder(),
          prefixText: _isNumericField(field.name) ? '₽ ' : null,
          suffixText: _isNumericField(field.name) ? 'руб.' : null,
          hintText: _getHintText(field.name),
        ),
        keyboardType: TextInputType.numberWithOptions(decimal: true),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Пожалуйста, заполните это поле';
          }
          if (_isNumericField(field.name)) {
            final numValue = double.tryParse(value);
            if (numValue == null) {
              return 'Введите числовое значение';
            }
            if (numValue < 0) {
              return 'Значение не может быть отрицательным';
            }
          }
          return null;
        },
        onFieldSubmitted: (_) {
          // Переход к следующему полю при нажатии Enter
          final currentIndex = widget.form.fields.indexOf(field);
          if (currentIndex < widget.form.fields.length - 1) {
            final nextField = widget.form.fields[currentIndex + 1];
            FocusScope.of(context).requestFocus(_focusNodes[nextField.name]);
          } else {
            // Если это последнее поле, скрываем клавиатуру
            FocusScope.of(context).unfocus();
          }
        },
      ),
    );
  }

  bool _isNumericField(String fieldName) {
    final lowerName = fieldName.toLowerCase();
    return lowerName.contains('сумм') ||
           lowerName.contains('стоимост') ||
           lowerName.contains('затрат') ||
           lowerName.contains('доход') ||
           lowerName.contains('расход') ||
           lowerName.contains('аренд') ||
           lowerName.contains('зарплат') ||
           lowerName.contains('инвестиц') ||
           lowerName.contains('вложен');
  }

  String _getHintText(String fieldName) {
    final lowerName = fieldName.toLowerCase();
    if (lowerName.contains('инвестиц') || lowerName.contains('вложен')) {
      return 'Например: 1500000';
    } else if (lowerName.contains('аренд')) {
      return 'Например: 50000';
    } else if (lowerName.contains('зарплат')) {
      return 'Например: 120000';
    } else if (lowerName.contains('доход')) {
      return 'Например: 300000';
    }
    return 'Введите значение';
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _fillExampleData,
                icon: Icon(Icons.lightbulb_outline),
                label: Text('Пример данных'),
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _isCalculating ? null : _calculate,
                icon: _isCalculating 
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(Icons.calculate),
                label: Text(_isCalculating ? 'Расчет...' : 'Рассчитать'),
              ),
            ),
          ],
        ),
        if (_isSaved) ...[
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              border: Border.all(color: Colors.green),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Text(
                  'Расчет сохранен в истории',
                  style: TextStyle(color: Colors.green.shade800),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildResultSection() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade50,
            Colors.green.shade50,
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Результат расчета',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          SizedBox(height: 16),
          if (_result!.isInfinite || _result! <= 0) ...[
            Icon(Icons.warning_amber, size: 64, color: Colors.orange),
            SizedBox(height: 16),
            Text(
              'Проект не окупится\nпри текущих параметрах',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.orange.shade800,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Рекомендуется пересмотреть\nпараметры инвестиций или доходности',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ] else ...[
            Icon(Icons.celebration, size: 64, color: Colors.green),
            SizedBox(height: 16),
            Text(
              'Окупаемость',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 8),
            Text(
              '${_result!.toStringAsFixed(1)} месяцев',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade800,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '(${(_result! / 12).toStringAsFixed(1)} лет)',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
          SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _exportResults,
            icon: Icon(Icons.share),
            label: Text('Экспорт результатов'),
          ),
        ],
      ),
    );
  }
}