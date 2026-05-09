import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/worker_model.dart';
import '../models/salary_model.dart';
import 'worker_detail_screen.dart'; // We will build this Ledger next!

class WorkerListScreen extends StatefulWidget {
  const WorkerListScreen({super.key});

  @override
  State<WorkerListScreen> createState() => _WorkerListScreenState();
}

class _WorkerListScreenState extends State<WorkerListScreen> {
  List<Worker> workers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWorkers();
  }

  Future<void> _loadWorkers() async {
    final data = await DatabaseHelper.instance.readAllWorkers();
    setState(() {
      workers = data;
      isLoading = false;
    });
  }

  // --- PREMIUM DIALOG TO ADD WORKER ---
  void _addWorkerDialog() {
    final nameCtrl = TextEditingController();
    final roleCtrl = TextEditingController();
    final salaryCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Register Engineer",
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F2027),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: _customDecoration("Full Name", Icons.person),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: roleCtrl,
              decoration: _customDecoration(
                "Role (e.g. Fitter)",
                Icons.engineering,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: salaryCtrl,
              keyboardType: TextInputType.number,
              decoration: _customDecoration("Base Salary", Icons.payments),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              if (nameCtrl.text.isNotEmpty) {
                final w = Worker(
                  name: nameCtrl.text,
                  role: roleCtrl.text,
                  phone: '',
                  baseSalary: double.tryParse(salaryCtrl.text) ?? 0.0,
                );
                await DatabaseHelper.instance.createWorker(w);
                Navigator.pop(context);
                _loadWorkers();
              }
            },
            child: const Text(
              "Register",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- PREMIUM DIALOG TO ADD TRANSACTIONS (LOANS/TIPS) ---
  void _showTransactionDialog(Worker worker, String type, Color color) {
    final amountController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.account_balance_wallet, color: color),
            const SizedBox(width: 10),
            Text(
              "Add $type",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "For ${worker.name}",
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: _customDecoration("Amount (PKR)", Icons.attach_money),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: _customDecoration("Notes/Reason", Icons.edit_note),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: color),
            onPressed: () async {
              if (amountController.text.isNotEmpty) {
                final txn = SalaryTransaction(
                  workerId: worker.id!,
                  date: DateTime.now().toString().split(' ')[0],
                  amount: double.tryParse(amountController.text) ?? 0.0,
                  type: type,
                  description: descController.text.isEmpty
                      ? "$type Payment"
                      : descController.text,
                );
                await DatabaseHelper.instance.addTransaction(txn);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("$type recorded successfully!"),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text("Save", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  InputDecoration _customDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF2C5364)),
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.transparent, // Blends into the Home Screen PageView
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : workers.isEmpty
          ? const Center(
              child: Text(
                "No team members registered yet.",
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(
                top: 16,
                left: 16,
                right: 16,
                bottom: 80,
              ), // Bottom padding for FAB
              itemCount: workers.length,
              itemBuilder: (context, index) {
                final w = workers[index];
                return TweenAnimationBuilder(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: Duration(milliseconds: 300 + (index * 100)),
                  builder: (context, double value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 20 * (1 - value)),
                        child: child,
                      ),
                    );
                  },
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ExpansionTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      collapsedShape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFF2C5364),
                        child: Text(
                          w.name[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.amber,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        w.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Text(
                        "${w.role} | Base: PKR ${w.baseSalary.toStringAsFixed(0)}",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                      children: [
                        const Divider(height: 1),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(20),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // ACTION CHIPS FOR FINANCES
                              Wrap(
                                alignment: WrapAlignment.spaceEvenly,
                                spacing: 8,
                                children: [
                                  _actionButton(
                                    w,
                                    "Loan / Advance",
                                    Icons.money_off,
                                    Colors.redAccent,
                                  ),
                                  _actionButton(
                                    w,
                                    "Bonus / Tip",
                                    Icons.card_giftcard,
                                    Colors.green,
                                  ),
                                  _actionButton(
                                    w,
                                    "Pay Salary",
                                    Icons.payments,
                                    Colors.blue,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // VIEW FULL LEDGER BUTTON
                              OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          WorkerDetailScreen(worker: w),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.receipt_long,
                                  color: Color(0xFF2C5364),
                                ),
                                label: const Text(
                                  "View Financial Ledger",
                                  style: TextStyle(
                                    color: Color(0xFF2C5364),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      // THE FLOATING ADD BUTTON
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addWorkerDialog,
        backgroundColor: Colors.orange,
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text(
          "Hire Worker",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _actionButton(Worker w, String title, IconData icon, Color color) {
    return InkWell(
      onTap: () => _showTransactionDialog(w, title.split(' ')[0], color),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
