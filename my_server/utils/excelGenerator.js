const XLSX = require('xlsx');

class ExcelGenerator {
  static createFranchiseCalculationTemplate(fields) {
    // Создаем новую рабочую книгу
    const wb = XLSX.utils.book_new();
    
    // Создаем данные для листа
    const data = [
      ['Параметр', 'Значение', 'Формула'],
      ['Базовая формула расчета ROI', '', '=(B7-B6)/B2']
    ];

    // Добавляем поля для ввода
    fields.forEach((field, index) => {
      data.push([field.name, '', field.cell]);
    });

    // Добавляем расчетные поля
    data.push(
      ['Ежемесячные расходы', '', '=SUM(B3:B5)'],
      ['Ежемесячный доход', '', ''],
      ['Чистая прибыль', '', '=B7-B6'],
      ['ROI (месяцы)', '', '=B2/B8'],
      ['Годовая доходность', '', '=B8*12/B2']
    );

    const ws = XLSX.utils.aoa_to_sheet(data);
    
    // Добавляем лист в книгу
    XLSX.utils.book_append_sheet(wb, ws, 'Расчет франшизы');
    
    return wb;
  }

  static generateExcelBuffer(workbook) {
    return XLSX.write(workbook, { type: 'buffer', bookType: 'xlsx' });
  }
}

module.exports = ExcelGenerator;