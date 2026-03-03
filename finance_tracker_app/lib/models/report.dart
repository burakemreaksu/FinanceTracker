class MonthlyReport {
  final int year;
  final int month;
  final double totalIncome;
  final double totalExpense;
  final double netBalance;

  MonthlyReport({
    required this.year,
    required this.month,
    required this.totalIncome,
    required this.totalExpense,
    required this.netBalance,
  });

  factory MonthlyReport.fromJson(Map<String, dynamic> json) {
    return MonthlyReport(
      year: json['year'],
      month: json['month'],
      totalIncome: (json['totalIncome'] as num).toDouble(),
      totalExpense: (json['totalExpense'] as num).toDouble(),
      netBalance: (json['netBalance'] as num).toDouble(),
    );
  }
}

class CategoryReport {
  final String categoryId;
  final String categoryName;
  final double totalAmount;
  final double percentage;

  CategoryReport({
    required this.categoryId,
    required this.categoryName,
    required this.totalAmount,
    required this.percentage,
  });

  factory CategoryReport.fromJson(Map<String, dynamic> json) {
    return CategoryReport(
      categoryId: json['categoryId'],
      categoryName: json['categoryName'],
      totalAmount: (json['totalAmount'] as num).toDouble(),
      percentage: (json['percentage'] as num).toDouble(),
    );
  }
}

class TrendItem {
  final int year;
  final int month;
  final double totalIncome;
  final double totalExpense;

  TrendItem({
    required this.year,
    required this.month,
    required this.totalIncome,
    required this.totalExpense,
  });

  factory TrendItem.fromJson(Map<String, dynamic> json) {
    return TrendItem(
      year: json['year'],
      month: json['month'],
      totalIncome: (json['totalIncome'] as num).toDouble(),
      totalExpense: (json['totalExpense'] as num).toDouble(),
    );
  }
}
