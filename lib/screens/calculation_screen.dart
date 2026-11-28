import 'package:flutter/material.dart';
import 'package:voltcheck/models/appliance.dart';
import 'package:voltcheck/models/history.dart';


class CalculationScreen extends StatefulWidget {
  const CalculationScreen({super.key});

  @override
  State<CalculationScreen> createState() => _CalculationScreenState();
}

class _CalculationScreenState extends State<CalculationScreen> {
  // This is our "Shopping Cart" for appliances
  List<Appliance> myAppliances = [];

  // Function to show a popup to add an appliance
  void _showAddApplianceDialog() {
    String name = "";
    double watts = 0;
    double hours = 0;
    int qty = 1;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Appliance"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(hintText: "Appliance Name (e.g. Fan)"),
                onChanged: (value) => name = value,
              ),
              TextField(
                decoration: const InputDecoration(hintText: "Watts (e.g. 60)"),
                keyboardType: TextInputType.number,
                onChanged: (value) => watts = double.tryParse(value) ?? 0,
              ),
              TextField(
                decoration: const InputDecoration(hintText: "Hours used per day"),
                keyboardType: TextInputType.number,
                onChanged: (value) => hours = double.tryParse(value) ?? 0,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  myAppliances.add(Appliance(
                    name: name,
                    watts: watts,
                    hoursPerDay: hours,
                    quantity: qty,
                  ));
                });
                Navigator.pop(context);
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("New Calculation"),
        backgroundColor: Colors.green,
      ),
      body: myAppliances.isEmpty
          ? const Center(child: Text("Your list is empty. Add an appliance!"))
          : ListView.builder(
              itemCount: myAppliances.length,
              itemBuilder: (context, index) {
                final app = myAppliances[index];
                return ListTile(
                  title: Text(app.name),
                  subtitle: Text("${app.watts}W | ${app.hoursPerDay} hrs/day"),
                );
              },
            ),
      // This is the button to add an appliance to THIS list
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddApplianceDialog,
        child: const Icon(Icons.add_to_photos),
      ),
    );
  }
}