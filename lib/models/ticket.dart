class Ticket {
  final int? ticketId;
  final int sectorsNumber;
  final int rowsNumber;
  final int seatsNumber;
  final String? programName;

  Ticket({
    this.ticketId,
    required this.sectorsNumber,
    required this.rowsNumber,
    required this.seatsNumber,
    this.programName,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      ticketId: json['ticketId'],
      sectorsNumber: json['sectorsNumber'] ?? 0,
      rowsNumber: json['rowsNumber'] ?? 0,
      seatsNumber: json['seatsNumber'] ?? 0,
      programName: json['programName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ticketId': ticketId,
      'sectorsNumber': sectorsNumber,
      'rowsNumber': rowsNumber,
      'seatsNumber': seatsNumber,
      'programName': programName,
    };
  }
}

