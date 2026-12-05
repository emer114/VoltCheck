import 'package:voltcheck/models/appliance.dart';

class CalculationHistory {
  final String title;
  final String dateRangeText;
  final int applianceCount;
  final double totalKWh;
  final double totalBill;
  final DateTime createdAt;
  final List<Appliance> appliances;
  final double rate;
  final int days;

  CalculationHistory({
    required this.title,
    required this.dateRangeText,
    required this.applianceCount,
    required this.totalKWh,
    required this.totalBill,
    required this.createdAt,
    this.appliances = const [],
    this.rate = 0,
    this.days = 0,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'dateRangeText': dateRangeText,
        'applianceCount': applianceCount,
        'totalKWh': totalKWh,
        'totalBill': totalBill,
        'createdAt': createdAt.toIso8601String(),
        'appliances': appliances.map((a) => a.toJson()).toList(),
        'rate': rate,
        'days': days,
      };

  factory CalculationHistory.fromJson(Map<String, dynamic> json) =>
      CalculationHistory(
        title: json['title'],
        dateRangeText: json['dateRangeText'],
        applianceCount: json['applianceCount'],
        totalKWh: (json['totalKWh'] as num).toDouble(),
        totalBill: (json['totalBill'] as num).toDouble(),
        createdAt: DateTime.parse(json['createdAt']),
        appliances: (json['appliances'] as List<dynamic>? ?? [])
            .map((e) => Appliance.fromJson(e as Map<String, dynamic>))
            .toList(),
        rate: (json['rate'] as num?)?.toDouble() ?? 0,
        days: json['days'] as int? ?? 0,
      );
}