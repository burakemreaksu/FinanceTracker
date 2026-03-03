class Transaction {
  final String id;
  final String accountId;
  final String accountName;
  final String categoryId;
  final String categoryName;
  final double amount;
  final String type; // "income" or "expense"
  final String? note;
  final String transactionDate;

  Transaction({
    required this.id,
    required this.accountId,
    required this.accountName,
    required this.categoryId,
    required this.categoryName,
    required this.amount,
    required this.type,
    this.note,
    required this.transactionDate,
  });
    

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      accountId: json['accountId'],
      accountName: json['accountName'],
      categoryId: json['categoryId'],
      categoryName: json['categoryName'],
      amount: json['amount'].toDouble(),
      type: json['type'],
      note: json['note'],
      transactionDate: json['transactionDate'],
    );
  }
}