class Program {
  final int? programId;
  final String programName;
  final String? description;
  final double programTime;
  final DateTime date;
  final int countOfTickets;
  final int price;
  final int? availableTickets;

  Program({
    this.programId,
    required this.programName,
    this.description,
    required this.programTime,
    required this.date,
    required this.countOfTickets,
    required this.price,
    this.availableTickets,
  });

  factory Program.fromJson(Map<String, dynamic> json) {
    return Program(
      programId: json['programId'],
      programName: json['programName'] ?? '',
      description: json['description'],
      programTime: (json['programTime'] ?? 0).toDouble(),
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      countOfTickets: json['countOfTickets'] ?? 0,
      price: json['price'] ?? 0,
      availableTickets: json['availableTickets'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'programId': programId,
      'programName': programName,
      'description': description,
      'programTime': programTime,
      'date': date.toIso8601String().split('T')[0],
      'countOfTickets': countOfTickets,
      'price': price,
    };
  }
}

