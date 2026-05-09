class SalaryTransaction {
  final int? id;
  final int workerId;
  final String date;
  final double amount;
  final String type; // 'Salary', 'Advance', or 'Bonus'
  final String description; // Reason for advance or payment

  SalaryTransaction({
    this.id,
    required this.workerId,
    required this.date,
    required this.amount,
    required this.type,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'workerId': workerId,
      'date': date,
      'amount': amount,
      'type': type,
      'description': description,
    };
  }

  static SalaryTransaction fromMap(Map<String, dynamic> map) {
    return SalaryTransaction(
      id: map['id'],
      workerId: map['workerId'],
      date: map['date'],
      amount: map['amount']?.toDouble() ?? 0.0,
      type: map['type'],
      description: map['description'],
    );
  }
}
