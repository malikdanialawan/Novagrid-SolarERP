class Project {
  final int? id;
  final int companyId;
  final String clientName;
  final String location;
  final String date; // Created Date
  final int installedPanels;
  final int structurePanels;
  final String rateWattage;
  final double ratePerWatt;
  final double extraExpenses;
  final String contractType;
  final String workerIds;

  // NEW V3 FIELDS
  final String status;
  final String startDate;
  final String endDate;

  Project({
    this.id,
    required this.companyId,
    required this.clientName,
    required this.location,
    required this.date,
    required this.installedPanels,
    required this.structurePanels,
    required this.rateWattage,
    required this.ratePerWatt,
    required this.extraExpenses,
    required this.contractType,
    required this.workerIds,
    this.status = 'Ongoing',
    this.startDate = '',
    this.endDate = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'companyId': companyId,
      'clientName': clientName,
      'location': location,
      'date': date,
      'installedPanels': installedPanels,
      'structurePanels': structurePanels,
      'rateWattage': rateWattage,
      'ratePerWatt': ratePerWatt,
      'extraExpenses': extraExpenses,
      'contractType': contractType,
      'workerIds': workerIds,
      'status': status,
      'startDate': startDate,
      'endDate': endDate,
    };
  }

  static Project fromMap(Map<String, dynamic> map) {
    return Project(
      id: map['id'],
      companyId: map['companyId'],
      clientName: map['clientName'],
      location: map['location'],
      date: map['date'],
      installedPanels: map['installedPanels'],
      structurePanels: map['structurePanels'],
      rateWattage: map['rateWattage'],
      ratePerWatt: map['ratePerWatt']?.toDouble() ?? 0.0,
      extraExpenses: map['extraExpenses']?.toDouble() ?? 0.0,
      contractType: map['contractType'] ?? 'Labor Only',
      workerIds: map['workerIds'] ?? '',
      status: map['status'] ?? 'Ongoing',
      startDate: map['startDate'] ?? '',
      endDate: map['endDate'] ?? '',
    );
  }
}
