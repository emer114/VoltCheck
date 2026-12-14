class Appliance {
  String name;
  double watts;
  double hoursPerDay;
  int quantity;

  Appliance({
    required this.name,
    required this.watts,
    required this.hoursPerDay,
    required this.quantity,
  });

  double calculateKWH(int days) => (watts * hoursPerDay * quantity / 1000) * days;

  Map<String, dynamic> toJson() => {
        'name': name,
        'watts': watts,
        'hoursPerDay': hoursPerDay,
        'quantity': quantity,
      };

  factory Appliance.fromJson(Map<String, dynamic> json) => Appliance(
        name: (json['name'] ?? 'Appliance').toString(),
        watts: (json['watts'] as num?)?.toDouble() ?? 0.0,
        hoursPerDay: (json['hoursPerDay'] as num?)?.toDouble() ?? 1.0,
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      );
}
