class BudgetStatus {
  final String budgetId;
  final String categoryName;
  final double limitAmount;
  final double spentAmount;
  final double remainingAmount;
  final double spentPercentage;
  final String warningLevel;

  BudgetStatus({
    required this.budgetId,
    required this.categoryName,
    required this.limitAmount,
    required this.spentAmount,
    required this.remainingAmount,
    required this.spentPercentage,
    required this.warningLevel,
  });

  factory BudgetStatus.fromJson(Map<String, dynamic> json) {
    return BudgetStatus(
        budgetId: json['budgetId'],
        categoryName: json['categoryName'],
        limitAmount: (json['limitAmount'] as num).toDouble(),
        spentAmount: (json['spentAmount'] as num).toDouble(),
        remainingAmount: (json['remainingAmount'] as num).toDouble(),
        spentPercentage: (json['spentPercentage'] as num).toDouble(),
        warningLevel: json['warningLevel'],
      );

  }


}