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

  double calculateKWH(int days) =>
      (watts * hoursPerDay * quantity / 1000) * days;

  Map<String, dynamic> toJson() => {
        'name': name,
        'watts': watts,
        'hoursPerDay': hoursPerDay,
        'quantity': quantity,
      };

  factory Appliance.fromJson(Map<String, dynamic> json) => Appliance(
        name: json['name'],
        watts: (json['watts'] as num).toDouble(),
        hoursPerDay: (json['hoursPerDay'] as num).toDouble(),
        quantity: json['quantity'],
      );
}