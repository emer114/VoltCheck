class Appliance {

String name;
double watts;
double hoursPerDay;
int quantity;

Appliance({
  required this.name,
  required this.watts,
  required this.hoursPerDay,
  required this.quantity
});

double calculateKWH(int days)
 => (watts * hoursPerDay * quantity/1000) *days;
  
}
