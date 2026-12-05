import 'package:flutter/material.dart';
import 'package:voltcheck/models/history.dart';

class HistoryDetailScreen extends StatelessWidget {
  final CalculationHistory history;

  const HistoryDetailScreen({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    final hasDetails = history.appliances.isNotEmpty && history.days > 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        toolbarHeight: 80,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              history.title.toUpperCase(),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 2),
            Text(
              hasDetails
                  ? "${history.days} Days  •  ₱${history.rate.toStringAsFixed(2)}/kWh"
                  : history.dateRangeText,
              style: const TextStyle(fontSize: 14, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!hasDetails) ...[
                Text(
                  "Walang naka-save na appliance details sa calculation na ito.",
                  style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 16),
              ] else
                for (var app in history.appliances) ...[
                  _billRow(
                    "${app.name}${app.quantity > 1 ? " (x${app.quantity})" : ""}",
                    "₱${(app.calculateKWH(history.days) * history.rate).toStringAsFixed(2)}",
                  ),
                  _formulaText(
                    "${app.watts.toStringAsFixed(0)}W × ${app.hoursPerDay.round()}h/day"
                    " × ${app.quantity} pc × ${history.days} days ÷ 1000"
                    " = ${app.calculateKWH(history.days).toStringAsFixed(2)} kWh",
                  ),
                  const SizedBox(height: 16),
                ],
              const Divider(),
              const SizedBox(height: 8),
              _billRow("Total kWh", history.totalKWh.toStringAsFixed(2)),
              const SizedBox(height: 16),
              _billRow(
                "Total Bill",
                "₱${history.totalBill.toStringAsFixed(2)}",
                big: true,
              ),
              if (hasDetails)
                _formulaText(
                  "${history.totalKWh.toStringAsFixed(2)} kWh × "
                  "₱${history.rate.toStringAsFixed(2)} = "
                  "₱${history.totalBill.toStringAsFixed(2)}",
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26)),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "BACK",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ),
    );
  }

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
}