class Employee {
  final int? employeeId;
  final String name;
  final String phoneNumber;
  final int employeeExperience;
  final double employeeSalary;
  final String employeeProfession;

  Employee({
    this.employeeId,
    required this.name,
    required this.phoneNumber,
    required this.employeeExperience,
    required this.employeeSalary,
    required this.employeeProfession,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      employeeId: json['employeeId'],
      name: json['name'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      employeeExperience: json['employeeExperience'] ?? 0,
      employeeSalary: (json['employeeSalary'] ?? 0).toDouble(),
      employeeProfession: json['employeeProfession'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'employeeId': employeeId,
      'name': name,
      'phoneNumber': phoneNumber,
      'employeeExperience': employeeExperience,
      'employeeSalary': employeeSalary,
      'employeeProfession': employeeProfession,
    };
  }
}

