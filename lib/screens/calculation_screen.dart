import 'package:flutter/material.dart';
import 'package:voltcheck/models/appliance.dart';
import 'package:voltcheck/models/history.dart';

class CalculationScreen extends StatefulWidget {
  const CalculationScreen({super.key});

  @override
  State<CalculationScreen> createState() => _CalculationScreenState();
}

class _CalculationScreenState extends State<CalculationScreen> {
  List<Appliance> myAppliances = [];
  final TextEditingController rateController = TextEditingController(text: "12.0");
  DateTime? startDate;
  DateTime? endDate;
  int calculatedDays = 30;
  String screenTitle = "MY ESTIMATION";

  void _deleteAppliance(int index) {
  setState(() {
    myAppliances.removeAt(index); // Burahin yung appliance sa pwesto na yan
  });
}

  // Function to edit the top title
  void _editTitle() {
    TextEditingController titleController = TextEditingController(text: screenTitle);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Rename Calculation"),
          content: TextField(
            controller: titleController,
            decoration: const InputDecoration(hintText: "Enter name (e.g. Kitchen)"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("CANCEL"),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  screenTitle = titleController.text;
                });
                Navigator.pop(context);
              },
              child: const Text("SAVE"),
            ),
          ],
        );
      },
    );
  }

  // Function to pick date range
  Future<void> _pickDateRange() async {
    final pickedRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2017),
      lastDate: DateTime(2050),
      initialDateRange: DateTimeRange(
        start: startDate ?? DateTime.now(),
        end: endDate ?? DateTime.now().add(const Duration(days: 30)),
      ),
    );

    if (pickedRange != null) {
      setState(() {
        startDate = pickedRange.start;
        endDate = pickedRange.end;
        calculatedDays = pickedRange.duration.inDays + 1;
      });
    }
  }

  // Function to show dialog with Slider for hours
  void _showAddApplianceDialog() {
    final formKey = GlobalKey<FormState>();
    String name = "";
    double watts = 0;
    double hours = 4; // default hours
    int qty = 1;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Appliance"),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setStateInDialog) {
              return Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        decoration: const InputDecoration(hintText: "Appliance Name (e.g. Fan)"),
                        onChanged: (value) => name = value,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Please add an appliance name";
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        decoration: const InputDecoration(hintText: "Watts (e.g. 60)"),
                        keyboardType: TextInputType.number,
                        onChanged: (value) => watts = double.tryParse(value) ?? 0,
                        validator: (value) {
                          final parsed = double.tryParse(value ?? "");
                          if (parsed == null || parsed <= 0) {
                            return "Enter a valid watt value";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      const Text("Hours used per day:"),
                      Slider(
                        value: hours,
                        min: 0,
                        max: 24,
                        divisions: 24,
                        label: "${hours.round()} hours",
                        activeColor: Colors.green,
                        onChanged: (double newValue) {
                          setStateInDialog(() {
                            hours = newValue;
                          });
                        },
                      ),
                      Text(
                        "${hours.round()} hours",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Quantity:", style: TextStyle(fontSize: 16)),
                          Row(
                            children: [
                              IconButton(
                                onPressed: () {
                                  setStateInDialog(() {
                                    if (qty > 1) qty--; // Huwag hayaang bumaba ng 1
                                  });
                                },
                                icon: const Icon(Icons.remove_circle_outline, color: Colors.green),
                              ),
                              Text(
                                "$qty",
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                onPressed: () {
                                  setStateInDialog(() {
                                    qty++; // Dagdagan ang quantity
                                  });
                                },
                                icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  setState(() {
                    myAppliances.add(Appliance(
                      name: name,
                      watts: watts,
                      hoursPerDay: hours,
                      quantity: qty,
                    ));
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  // Summary Result Dialog
  void _showSummaryResult(double rate, int days) {
    double grandTotalkWh = 0;
    for (var app in myAppliances) {
      grandTotalkWh += app.calculateKWH(days);
    }
    double grandTotalBill = grandTotalkWh * rate;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Calculation Summary"),
          scrollable: true,
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Period: $days Days"),
                Text("Rate: ₱${rate.toStringAsFixed(2)}/kWh"),
                const Divider(),
                
                Flexible(
                  
                
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: myAppliances.length,
                    itemBuilder: (context, i) {
                      final app = myAppliances[i];
                      double kwh = app.calculateKWH(days);
                      return Text("${app.name} (${app.hoursPerDay.round()}h/day): "
                      "${kwh.toStringAsFixed(2)}kWh "
                       "(₱${(kwh * rate).toStringAsFixed(2)})");
                    },
                  ),
                ),
                const Divider(),
                Text("Total kWh: ${grandTotalkWh.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                Text("Total Bill: ₱${grandTotalBill.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.green)),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("CANCEL"),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        final history = CalculationHistory(
                          title: screenTitle,
                          dateRangeText: startDate == null || endDate == null
                              ? "$days Days"
                              : "${startDate!.day}/${startDate!.month} - ${endDate!.day}/${endDate!.month}",
                          applianceCount: myAppliances.length,
                          totalKWh: grandTotalkWh,
                          totalBill: grandTotalBill,
                          createdAt: DateTime.now(),
                        );
                        Navigator.pop(context); // Close summary
                        Navigator.pop(context, history); // Return to home
                      },
                      child: const Text("SAVE TO HISTORY"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(screenTitle),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: _editTitle,
            tooltip: "Rename",
          ),
        ],
      ),
      body: Column(
        children: [
          // Rate and Date Picker inputs
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                TextField(
                  controller: rateController,
                  decoration: const InputDecoration(
                    labelText: "Rate (₱/kWh)",
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: _pickDateRange,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: "Billing Period (Date Range)",
                      border: OutlineInputBorder(),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          startDate == null || endDate == null
                              ? "Select Start & End Date"
                              : "${startDate!.month}/${startDate!.day}/${startDate!.year} - ${endDate!.month}/${endDate!.day}/${endDate!.year}",
                        ),
                        const Icon(Icons.calendar_today, color: Colors.green),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // List of appliances added
          Expanded(
            child: myAppliances.isEmpty
                ? const Center(child: Text("Your list is empty. Add an appliance!"))
                : ListView.builder(
                    itemCount: myAppliances.length,
                    itemBuilder: (context, index) {
                      final app = myAppliances[index];
                      return ListTile(
                        title: Text(app.name),
                        subtitle: Text("${app.watts}W | ${app.hoursPerDay.round()} hrs/day"),
                        
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () {
                              _deleteAppliance(index); // Burahin agad pag clinick
                            },
                          ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddApplianceDialog,
        backgroundColor: Colors.green,
        child: const Icon(Icons.add_to_photos, color: Colors.white),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            minimumSize: const Size(double.infinity, 50),
          ),
          onPressed: myAppliances.isEmpty
              ? null
              : () {
                  double rate = double.tryParse(rateController.text) ?? 12.0;
                  int days = calculatedDays;
                  _showSummaryResult(rate, days);
                },
          child: const Text(
            'CALCULATE TOTAL',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      ),

      

    );
  }
}