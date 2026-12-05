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
  final TextEditingController rateController =
      TextEditingController(text: "12.0");
  DateTime? startDate;
  DateTime? endDate;
  int calculatedDays = 30;
  String screenTitle = "MY ESTIMATION";

  @override
  void dispose() {
    rateController.dispose();
    super.dispose();
  }

  // ====== DELETE APPLIANCE ======
  void _deleteAppliance(int index) {
    setState(() {
      myAppliances.removeAt(index);
    });
  }

  // ====== EDIT TITLE ======
  void _editTitle() {
    TextEditingController titleController =
        TextEditingController(text: screenTitle);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Rename Calculation"),
          content: TextField(
            controller: titleController,
            decoration:
                const InputDecoration(hintText: "Enter name (e.g. Kitchen)"),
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

  // ====== PICK DATE RANGE ======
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

  // ====== ADD APPLIANCE DIALOG ======
  void _showAddApplianceDialog() {
    final formKey = GlobalKey<FormState>();
    String name = "";
    double watts = 0;
    double hours = 4;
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
                        decoration: const InputDecoration(
                            hintText: "Appliance Name (e.g. Fan)"),
                        onChanged: (value) => name = value,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Please add an appliance name";
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        decoration:
                            const InputDecoration(hintText: "Watts (e.g. 60)"),
                        keyboardType: TextInputType.number,
                        onChanged: (value) =>
                            watts = double.tryParse(value) ?? 0,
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
                          const Text("Quantity:",
                              style: TextStyle(fontSize: 16)),
                          Row(
                            children: [
                              IconButton(
                                onPressed: () {
                                  setStateInDialog(() {
                                    if (qty > 1) qty--;
                                  });
                                },
                                icon: const Icon(Icons.remove_circle_outline,
                                    color: Colors.green),
                              ),
                              Text(
                                "$qty",
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                onPressed: () {
                                  setStateInDialog(() {
                                    qty++;
                                  });
                                },
                                icon: const Icon(Icons.add_circle_outline,
                                    color: Colors.green),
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

  // ====== SUMMARY POP UP ======
  void _showSummaryResult(double rate, int days) {
    double grandTotalkWh = 0;
    for (var app in myAppliances) {
      grandTotalkWh += app.calculateKWH(days);
    }
    double grandTotalBill = grandTotalkWh * rate;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          clipBehavior: Clip.antiAlias,
          backgroundColor: const Color(0xFFF4F7F5),
          child: ConstrainedBox(
            // Hindi lalampas sa 80% ng screen height
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(dialogContext).size.height * 0.8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ---------- HEADER (fixed) ----------
                Container(
                  width: double.infinity,
                  color: Colors.green,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Calculation Summary",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "$days Days  •  ₱${rate.toStringAsFixed(2)}/kWh",
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),

                // ---------- SCROLLABLE CONTENT ----------
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var app in myAppliances) ...[
                            _billRow(
                              app.name,
                              "₱${(app.calculateKWH(days) * rate).toStringAsFixed(2)}",
                            ),
                            _formulaText(
                              "${app.watts.toStringAsFixed(0)}W × ${app.hoursPerDay.round()}h/day"
                              " × ${app.quantity} pc × $days days ÷ 1000"
                              " = ${app.calculateKWH(days).toStringAsFixed(2)} kWh",
                            ),
                            const SizedBox(height: 14),
                          ],

                          const Divider(),
                          const SizedBox(height: 8),

                          _billRow(
                              "Total kWh", grandTotalkWh.toStringAsFixed(2)),
                          const SizedBox(height: 14),

                          _billRow(
                            "Total Bill",
                            "₱${grandTotalBill.toStringAsFixed(2)}",
                            big: true,
                          ),
                          _formulaText(
                            "${myAppliances.map((a) => "${a.name} ${(a.calculateKWH(days) * rate).toStringAsFixed(2)}").join(" + ")}"
                            " = ${grandTotalBill.toStringAsFixed(2)}",
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // ---------- BUTTONS (fixed, same style) ----------
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _summaryButton(
                        label: "SAVE TO HISTORY",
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
  appliances: List.of(myAppliances),
  rate: rate,
  days: days,
);
                          Navigator.pop(dialogContext); // isara ang pop up
                          Navigator.pop(context, history); // balik sa home
                        },
                      ),
                      const SizedBox(height: 8),
                      _summaryButton(
                        label: "CANCEL",
                        onPressed: () => Navigator.pop(dialogContext),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ====== HELPERS FOR SUMMARY POP UP ======

  // "Label : Value" row
  Widget _billRow(String label, String value, {bool big = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: big ? 20 : 17,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1B2A1F),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Text(":",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: big ? 24 : 17,
            fontWeight: FontWeight.bold,
            color: big ? Colors.green.shade700 : const Color(0xFF1B2A1F),
          ),
        ),
      ],
    );
  }

  // Green explanation text under each row
  Widget _formulaText(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        text,
        style:
            TextStyle(fontSize: 14, color: Colors.green.shade700, height: 1.4),
      ),
    );
  }

  // Same button for everything: full width, rounded, green
  Widget _summaryButton(
      {required String label, required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  // ====== MAIN SCREEN ======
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
                ? const Center(
                    child: Text("Your list is empty. Add an appliance!"))
                : ListView.builder(
                    itemCount: myAppliances.length,
                    itemBuilder: (context, index) {
                      final app = myAppliances[index];
                      return ListTile(
                        title: Text(app.name),
                        subtitle: Text(
                            "${app.watts}W | ${app.hoursPerDay.round()} hrs/day | x${app.quantity}"),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.red),
                          onPressed: () => _deleteAppliance(index),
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
