class Budget {
  final String id;
  final String categoryId;
  final String categoryName;
  final String period;
  final double limitAmount;
  final String startDate;
  final String endDate;

  Budget({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.period,
    required this.limitAmount,
    required this.startDate,
    required this.endDate,
  });


  factory Budget.fromJson(Map<String, dynamic> json){
    return Budget(
        id: json['id'],
        categoryId: json['categoryId'],
        categoryName: json['categoryName'],
        period: json['period'],
        limitAmount: (json['limitAmount'] as num).toDouble(),
        startDate: json['startDate'],
        endDate: json['endDate'],
    );

  }

  
}