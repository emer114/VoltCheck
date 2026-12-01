class CalculationHistory {
  final String title;
  final String dateRangeText;
  final int applianceCount;
  final double totalKWh;
  final double totalBill;
  final DateTime createdAt;

  CalculationHistory({
    required this.title,
    required this.dateRangeText,
    required this.applianceCount,
    required this.totalKWh,
    required this.totalBill,
    required this.createdAt,
  });

  // PACKING: Convert the object into a simple Map (which converts to JSON text)
  Map<String, dynamic> toJson() => {
    'title': title,
    'dateRangeText': dateRangeText,
    'applianceCount': applianceCount,
    'totalKWh': totalKWh,
    'totalBill': totalBill,
    'createdAt': createdAt.toIso8601String(), // Dates must be saved as text
  };

  // UNPACKING: Convert the text back into a usable object
  factory CalculationHistory.fromJson(Map<String, dynamic> json) => CalculationHistory(
    title: json['title'],
    dateRangeText: json['dateRangeText'],
    applianceCount: json['applianceCount'],
    totalKWh: json['totalKWh'],
    totalBill: json['totalBill'],
    createdAt: DateTime.parse(json['createdAt']),
  );
}