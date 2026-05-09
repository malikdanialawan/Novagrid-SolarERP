class Worker {
  final int? id;
  final String name;
  final String phone;
  final String role; // e.g., "Technician", "Engineer"
  final String? imagePath;
  final double baseSalary; // V2 Feature: Monthly fixed salary

  Worker({
    this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.imagePath,
    required this.baseSalary,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'role': role,
      'imagePath': imagePath,
      'baseSalary': baseSalary,
    };
  }

  static Worker fromMap(Map<String, dynamic> map) {
    return Worker(
      id: map['id'],
      name: map['name'],
      phone: map['phone'],
      role: map['role'],
      imagePath: map['imagePath'],
      baseSalary: map['baseSalary']?.toDouble() ?? 0.0,
    );
  }
}
