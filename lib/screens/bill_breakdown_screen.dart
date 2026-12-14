import 'package:flutter/material.dart';
import 'package:voltcheck/models/appliance.dart';
import 'package:voltcheck/models/history.dart';
import 'package:voltcheck/services/app_settings.dart';

class BillBreakdownScreen extends StatelessWidget {
  final String title;
  final String periodLabel;
  final int days;
  final double rate;
  final List<Appliance> appliances;
  final double totalKWh;
  final double totalBill;
  final bool showSaveButton;

  const BillBreakdownScreen({
    super.key,
    required this.title,
    required this.periodLabel,
    required this.days,
    required this.rate,
    required this.appliances,
    required this.totalKWh,
    required this.totalBill,
    this.showSaveButton = false,
  });

  String _formatDailyDuration(double hoursPerDay) {
    if (hoursPerDay < 1.0) {
      final mins = (hoursPerDay * 60).round();
      return "$mins ${mins == 1 ? 'min' : 'mins'}/day";
    }
    if (hoursPerDay % 1 == 0) {
      final hrs = hoursPerDay.round();
      return "$hrs ${hrs == 1 ? 'hr' : 'hrs'}/day";
    }
    return "${hoursPerDay.toStringAsFixed(1)} hrs/day";
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currency = AppSettings.instance.currencySymbol;
    final primaryGreen =
        isDark ? const Color(0xFF69F0AE) : const Color(0xFF1B5E20);
    final secondaryGreen =
        isDark ? const Color(0xFF81C784) : const Color(0xFF2E7D32);
    final cardSurface =
        isDark ? const Color(0xFF1A1F24) : const Color(0xFFF4F9F5);
    final highlightSurface =
        isDark ? const Color(0xFF16241B) : const Color(0xFFE8F5E9);
    final primaryText = isDark ? Colors.white : Colors.black87;

    Appliance? topConsumer;
    double topConsumerKWh = -1;
    for (final app in appliances) {
      final kwh = app.calculateKWH(days);
      if (kwh > topConsumerKWh) {
        topConsumerKWh = kwh;
        topConsumer = app;
      }
    }

    String? energyTip;
    if (topConsumer != null && topConsumerKWh > 0) {
      final double reduceHours = topConsumer.hoursPerDay >= 2.0
          ? 1.0
          : (topConsumer.hoursPerDay * 0.25);
      final double savedKWh =
          (topConsumer.watts * reduceHours * topConsumer.quantity / 1000) * days;
      final double savedCost = savedKWh * rate;
      final String savedTimeLabel = reduceHours >= 1.0
          ? "${reduceHours.round()} hr"
          : "${(reduceHours * 60).round()} mins";

      energyTip =
          "Tip: Reducing ${topConsumer.name} by $savedTimeLabel/day saves "
          "${savedKWh.toStringAsFixed(2)} kWh ($currency${savedCost.toStringAsFixed(2)}) in $days days.";
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF101316) : Colors.white,
      appBar: AppBar(
        backgroundColor:
            isDark ? const Color(0xFF14181C) : const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 68,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              periodLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white70,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: cardSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFF2ECC71).withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF2ECC71).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.bolt,
                          color: primaryGreen,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Electricity Rate",
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[500],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              "$currency${rate.toStringAsFixed(2)} / kWh",
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: primaryGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 30,
                  width: 1,
                  color: Colors.grey.withValues(alpha: 0.3),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF2ECC71).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.calendar_today,
                          color: primaryGreen,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Duration",
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[500],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              "$days ${days == 1 ? 'Day' : 'Days'}",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: primaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "APPLIANCE BREAKDOWN (${appliances.length})",
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.6,
                    color: Colors.grey[500],
                  ),
                ),
                Text(
                  "${totalKWh.toStringAsFixed(2)} kWh total",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: secondaryGreen,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              children: [
                if (appliances.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      "No detailed appliance list saved for this older record.",
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  )
                else
                  ...appliances.map((app) {
                    final double kwh = app.calculateKWH(days);
                    final double cost = kwh * rate;
                    final double sharePercent =
                        totalKWh > 0 ? (kwh / totalKWh) * 100 : 0;
                    final bool isTop =
                        app == topConsumer && appliances.length > 1;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: _buildBreakdownRow(
                        label: app.quantity > 1
                            ? "${app.name} (×${app.quantity})"
                            : app.name,
                        badgeText: isTop ? "Top Consumer" : null,
                        amountText: "$currency${cost.toStringAsFixed(2)}",
                        formulaText:
                            "${app.watts.round()}W × ${_formatDailyDuration(app.hoursPerDay)} × $days days = ${kwh.toStringAsFixed(2)} kWh (${sharePercent.toStringAsFixed(0)}%)\n"
                            "${kwh.toStringAsFixed(2)} kWh × $currency${rate.toStringAsFixed(2)} = $currency${cost.toStringAsFixed(2)}",
                        primaryText: primaryText,
                        secondaryGreen: secondaryGreen,
                      ),
                    );
                  }),
                if (energyTip != null) ...[
                  const Divider(height: 16, thickness: 1),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: highlightSurface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFF2ECC71).withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          color: primaryGreen,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            energyTip,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: primaryGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
            decoration: BoxDecoration(
              color: highlightSurface,
              border: Border(
                top: BorderSide(
                  color: const Color(0xFF2ECC71).withValues(alpha: 0.4),
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Text(
                          "Total Bill Amount",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: primaryText,
                          ),
                        ),
                      ),
                      Text(
                        ":",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: primaryText,
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          "$currency${totalBill.toStringAsFixed(2)}",
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: primaryGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (showSaveButton) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2ECC71),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () {
                          final history = CalculationHistory(
                            title: title,
                            dateRangeText: periodLabel,
                            applianceCount: appliances.length,
                            totalKWh: totalKWh,
                            totalBill: totalBill,
                            createdAt: DateTime.now(),
                            days: days,
                            rate: rate,
                            appliances: List<Appliance>.from(appliances),
                          );
                          Navigator.pop(context, history);
                        },
                        icon: const Icon(Icons.save_alt, size: 20),
                        label: const Text(
                          "SAVE TO HISTORY",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownRow({
    required String label,
    required String amountText,
    required String formulaText,
    required Color primaryText,
    required Color secondaryGreen,
    String? badgeText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: primaryText,
                    ),
                  ),
                  if (badgeText != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        badgeText,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[700],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Text(
              ":",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: primaryText,
              ),
            ),
            Expanded(
              flex: 4,
              child: Text(
                amountText,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: primaryText,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          formulaText,
          style: TextStyle(
            fontSize: 12.5,
            height: 1.35,
            color: secondaryGreen,
          ),
        ),
      ],
    );
  }
}
