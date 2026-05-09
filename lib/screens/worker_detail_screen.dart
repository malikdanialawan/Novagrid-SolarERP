import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/worker_model.dart';
import '../models/salary_model.dart';

class WorkerDetailScreen extends StatefulWidget {
  final Worker worker;
  const WorkerDetailScreen({super.key, required this.worker});

  @override
  State<WorkerDetailScreen> createState() => _WorkerDetailScreenState();
}

class _WorkerDetailScreenState extends State<WorkerDetailScreen> {
  List<SalaryTransaction> transactions = [];
  bool isLoading = true;

  double totalLoans = 0;
  double totalBonuses = 0;
  double totalPaid = 0;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final data = await DatabaseHelper.instance.getWorkerHistory(
      widget.worker.id!,
    );

    double tempLoans = 0;
    double tempBonuses = 0;
    double tempPaid = 0;

    for (var txn in data) {
      if (txn.type == 'Loan') tempLoans += txn.amount;
      if (txn.type == 'Bonus') tempBonuses += txn.amount;
      if (txn.type == 'Pay' || txn.type == 'Salary') tempPaid += txn.amount;
    }

    setState(() {
      transactions = data;
      totalLoans = tempLoans;
      totalBonuses = tempBonuses;
      totalPaid = tempPaid;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        title: const Text(
          "FINANCIAL LEDGER",
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0F2027), Color(0xFF2C5364)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        foregroundColor: Colors.white,
        elevation: 10,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : Column(
              children: [
                _buildProfileHeader(),
                _buildFinancialSummary(),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "TRANSACTION HISTORY",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: transactions.isEmpty
                      ? const Center(
                          child: Text(
                            "No transactions recorded yet.",
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          itemCount: transactions.length,
                          itemBuilder: (context, index) {
                            final txn = transactions[index];
                            // Logic to color code the transaction
                            Color iconColor = Colors.blue;
                            IconData icon = Icons.payments;
                            if (txn.type == 'Loan') {
                              iconColor = Colors.redAccent;
                              icon = Icons.money_off;
                            } else if (txn.type == 'Bonus') {
                              iconColor = Colors.green;
                              icon = Icons.card_giftcard;
                            }

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              elevation: 0,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 8,
                                ),
                                leading: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: iconColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(icon, color: iconColor),
                                ),
                                title: Text(
                                  txn.description,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                subtitle: Text(
                                  "${txn.type} • ${txn.date}",
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                  ),
                                ),
                                trailing: Text(
                                  "PKR ${txn.amount.toStringAsFixed(0)}",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: iconColor,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  // --- TOP WORKER PROFILE ---
  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: const Color(0xFF2C5364),
            child: Text(
              widget.worker.name[0].toUpperCase(),
              style: const TextStyle(
                fontSize: 35,
                color: Colors.amber,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            widget.worker.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F2027),
            ),
          ),
          Text(
            "${widget.worker.role} | Base Salary: PKR ${widget.worker.baseSalary.toStringAsFixed(0)}",
            style: const TextStyle(
              color: Colors.blueGrey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // --- MIDDLE FINANCIAL SUMMARY CARDS ---
  Widget _buildFinancialSummary() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        children: [
          _summaryCard(
            "Total Advances",
            "PKR ${totalLoans.toStringAsFixed(0)}",
            Colors.redAccent,
            Icons.trending_down,
          ),
          const SizedBox(width: 15),
          _summaryCard(
            "Bonuses/Tips",
            "PKR ${totalBonuses.toStringAsFixed(0)}",
            Colors.green,
            Icons.trending_up,
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(String title, String amount, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 10),
            Text(
              amount,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
