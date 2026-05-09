import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/company_model.dart';
import '../models/project_model.dart';

class AddProjectScreen extends StatefulWidget {
  final Company company;
  final Project? project; // If null = New Project. If provided = Edit Project.

  const AddProjectScreen({super.key, required this.company, this.project});

  @override
  State<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends State<AddProjectScreen> {
  final _clientController = TextEditingController();
  final _locationController = TextEditingController();
  final _installedPanelsController = TextEditingController();
  final _structurePanelsController = TextEditingController();
  final _wattageController = TextEditingController();
  final _rateController = TextEditingController();
  final _extraExpController = TextEditingController();
  final _workerInputController =
      TextEditingController(); // For typing worker names

  String _contractType = 'Labor Only';
  String _status = 'Ongoing';
  String _startDate = '';
  String _endDate = '';

  // List to hold the dynamically typed workers
  List<String> _assignedWorkers = [];

  bool get isEditing => widget.project != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final p = widget.project!;
      _clientController.text = p.clientName;
      _locationController.text = p.location;
      _installedPanelsController.text = p.installedPanels.toString();
      _structurePanelsController.text = p.structurePanels.toString();
      _wattageController.text = p.rateWattage;
      _rateController.text = p.ratePerWatt.toString();
      _extraExpController.text = p.extraExpenses.toString();

      _contractType = p.contractType;
      _status = p.status;
      _startDate = p.startDate;
      _endDate = p.endDate;

      // Load existing workers into the list
      if (p.workerIds.isNotEmpty) {
        _assignedWorkers = p.workerIds.split(',').map((e) => e.trim()).toList();
      }
    } else {
      _startDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFF2C5364)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        String formattedDate = DateFormat('yyyy-MM-dd').format(picked);
        if (isStart)
          _startDate = formattedDate;
        else
          _endDate = formattedDate;
      });
    }
  }

  void _addWorker() {
    if (_workerInputController.text.trim().isNotEmpty) {
      setState(() {
        _assignedWorkers.add(_workerInputController.text.trim());
        _workerInputController.clear();
      });
    }
  }

  void _removeWorker(String worker) {
    setState(() {
      _assignedWorkers.remove(worker);
    });
  }

  void _saveProject() async {
    if (_clientController.text.isEmpty || _locationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter Client Name and Location'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final project = Project(
      id: isEditing ? widget.project!.id : null,
      companyId: widget.company.id!,
      clientName: _clientController.text,
      location: _locationController.text,
      date: isEditing
          ? widget.project!.date
          : DateFormat('yyyy-MM-dd').format(DateTime.now()),
      installedPanels: int.tryParse(_installedPanelsController.text) ?? 0,
      structurePanels: int.tryParse(_structurePanelsController.text) ?? 0,
      rateWattage: _wattageController.text,
      ratePerWatt: double.tryParse(_rateController.text) ?? 0.0,
      extraExpenses: double.tryParse(_extraExpController.text) ?? 0.0,
      contractType: _contractType,
      workerIds: _assignedWorkers.join(
        ', ',
      ), // Saves the list as a comma-separated string!
      status: _status,
      startDate: _startDate,
      endDate: _endDate,
    );

    if (isEditing) {
      await DatabaseHelper.instance.updateProject(project);
    } else {
      await DatabaseHelper.instance.createProject(project);
    }

    if (mounted) Navigator.pop(context, true);
  }

  // --- UI HELPER WIDGETS ---
  InputDecoration _customDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF2C5364)),
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.orange, width: 2),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F2027),
              letterSpacing: 1.2,
            ),
          ),
          const Divider(height: 30, thickness: 1),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        title: Text(
          isEditing ? "EDIT PROJECT" : "NEW PROJECT",
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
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
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // --- SECTION 1: CLIENT ---
            _buildSectionCard(
              title: "CLIENT PROFILE",
              children: [
                TextField(
                  controller: _clientController,
                  decoration: _customDecoration("Client Name", Icons.person),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: _locationController,
                  decoration: _customDecoration(
                    "Site Location",
                    Icons.location_on,
                  ),
                ),
              ],
            ),

            // --- SECTION 2: TIMELINE & STATUS ---
            _buildSectionCard(
              title: "TIMELINE & STATUS",
              children: [
                DropdownButtonFormField<String>(
                  value: _status,
                  decoration: _customDecoration(
                    "Current Status",
                    Icons.assignment_turned_in,
                  ),
                  dropdownColor: Colors.white,
                  items: ['Ongoing', 'Completed', 'On Hold', 'Cancelled']
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(
                            s,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _status = val!),
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _selectDate(context, true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.play_circle_fill,
                                color: Colors.blueGrey,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _startDate.isEmpty ? "Start Date" : _startDate,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: InkWell(
                        onTap: () => _selectDate(context, false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _endDate.isEmpty ? "End Date" : _endDate,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // --- SECTION 3: ENGINEERING TEAM (NEW) ---
            _buildSectionCard(
              title: "ON-SITE TEAM",
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _workerInputController,
                        decoration: _customDecoration(
                          "Type Worker Name...",
                          Icons.engineering,
                        ),
                        onSubmitted: (value) =>
                            _addWorker(), // Pressing Enter adds them too!
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.add, color: Colors.white),
                        onPressed: _addWorker,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                // Display the dynamic chips here
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _assignedWorkers.map((workerName) {
                    return Chip(
                      label: Text(
                        workerName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      backgroundColor: const Color(0xFF2C5364),
                      deleteIconColor: Colors.redAccent,
                      onDeleted: () => _removeWorker(workerName),
                    );
                  }).toList(),
                ),
              ],
            ),

            // --- SECTION 4: TECH & FINANCES ---
            _buildSectionCard(
              title: "TECH & FINANCES",
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _installedPanelsController,
                        keyboardType: TextInputType.number,
                        decoration: _customDecoration(
                          "Total Panels",
                          Icons.grid_on,
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: TextField(
                        controller: _structurePanelsController,
                        keyboardType: TextInputType.number,
                        decoration: _customDecoration(
                          "Structures",
                          Icons.foundation,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _wattageController,
                        decoration: _customDecoration("Wattage", Icons.bolt),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: TextField(
                        controller: _rateController,
                        keyboardType: TextInputType.number,
                        decoration: _customDecoration(
                          "Rate/W (PKR)",
                          Icons.payments,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: _extraExpController,
                  keyboardType: TextInputType.number,
                  decoration: _customDecoration(
                    "Extra/Civil Cost",
                    Icons.money_off,
                  ),
                ),
                const SizedBox(height: 15),
                DropdownButtonFormField<String>(
                  value: _contractType,
                  decoration: _customDecoration(
                    "Contract Type",
                    Icons.handshake,
                  ),
                  dropdownColor: Colors.white,
                  items: ['Labor Only', 'Turnkey', 'Consultancy']
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(
                            s,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _contractType = val!),
                ),
              ],
            ),

            // --- SAVE BUTTON ---
            Container(
              width: double.infinity,
              height: 60,
              margin: const EdgeInsets.only(bottom: 30),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [Colors.orange, Colors.deepOrangeAccent],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _saveProject,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  isEditing ? "UPDATE PROJECT" : "DEPLOY PROJECT",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
