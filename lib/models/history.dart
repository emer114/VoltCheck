import 'package:voltcheck/models/appliance.dart';

class CalculationHistory {
  final String title;
  final String dateRangeText;
  final int applianceCount;
  final double totalKWh;
  final double totalBill;
  final DateTime createdAt;
  final int days;
  final double rate;
  final List<Appliance> appliances;

  CalculationHistory({
    required this.title,
    required this.dateRangeText,
    required this.applianceCount,
    required this.totalKWh,
    required this.totalBill,
    required this.createdAt,
    this.days = 30,
    this.rate = 12.0,
    this.appliances = const [],
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'dateRangeText': dateRangeText,
        'applianceCount': applianceCount,
        'totalKWh': totalKWh,
        'totalBill': totalBill,
        'createdAt': createdAt.toIso8601String(),
        'days': days,
        'rate': rate,
        'appliances': appliances.map((a) => a.toJson()).toList(),
      };

    factory CalculationHistory.fromJson(Map<String, dynamic> json) =>
      CalculationHistory(
        title: (json['title'] ?? 'MY ESTIMATION').toString(),
        dateRangeText: (json['dateRangeText'] ?? '30 Days').toString(),
        applianceCount: (json['applianceCount'] as num?)?.toInt() ?? 0,
        totalKWh: (json['totalKWh'] as num?)?.toDouble() ?? 0.0,
        totalBill: (json['totalBill'] as num?)?.toDouble() ?? 0.0,
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
            : DateTime.now(),
        days: (json['days'] as num?)?.toInt() ?? 30,
        rate: (json['rate'] as num?)?.toDouble() ?? 12.0,
        appliances: (json['appliances'] as List<dynamic>?)
                ?.map((e) => Appliance.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );

}