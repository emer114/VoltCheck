import 'package:flutter/material.dart';
import 'package:voltcheck/services/app_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

    void _showCurrencyPicker(BuildContext context, AppSettings settings) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: RadioGroup<String>(
            groupValue: settings.currencyCode,
            onChanged: (val) {
              if (val != null) settings.setCurrencyCode(val);
              Navigator.pop(ctx);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[500],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Display Currency',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ),
                ...AppSettings.supportedCurrencies.map(
                  (currency) => RadioListTile<String>(
                    title: Text(currency.label),
                    value: currency.code,
                    activeColor: const Color(0xFF2ECC71),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showRateEditor(BuildContext context, AppSettings settings) {
    final controller =
        TextEditingController(text: settings.defaultRate.toStringAsFixed(2));
    String? errorText;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Default Electricity Rate'),
              content: TextField(
                controller: controller,
                autofocus: true,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Rate (${settings.currencySymbol}/kWh)',
                  errorText: errorText,
                  border: const OutlineInputBorder(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('CANCEL'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2ECC71),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final parsed = double.tryParse(controller.text.trim());
                    if (parsed == null || parsed <= 0) {
                      setDialogState(() {
                        errorText = 'Enter a rate greater than 0';
                      });
                      return;
                    }
                    settings.setDefaultRate(parsed);
                    Navigator.pop(ctx);
                  },
                  child: const Text('SAVE'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      Future.delayed(const Duration(milliseconds: 300), () {
        controller.dispose();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final isDark = settings.isDarkMode;
        final sectionHeaderColor =
            isDark ? Colors.greenAccent : const Color(0xFF1B5E20);

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Settings',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor:
                isDark ? const Color(0xFF14181C) : const Color(0xFF2ECC71),
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  'Preferences',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: sectionHeaderColor,
                  ),
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text(
                  'Dark Mode',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(isDark ? 'On' : 'Off (Light Default)'),
                activeThumbColor: const Color(0xFF2ECC71),
                value: isDark,
                onChanged: (val) => settings.setDarkMode(val),
              ),
              ListTile(
                leading: const Icon(Icons.payments_outlined),
                title: const Text(
                  'Display Currency',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(settings.currentCurrency.label),
                onTap: () => _showCurrencyPicker(context, settings),
              ),
              ListTile(
                leading: const Icon(Icons.bolt_outlined),
                title: const Text(
                  'Default Electricity Energy Cost',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${settings.currencySymbol}${settings.defaultRate.toStringAsFixed(2)}/kWh',
                ),
                onTap: () => _showRateEditor(context, settings),
              ),
              const Divider(height: 28),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  'Display & Accessibility',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: sectionHeaderColor,
                  ),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.format_size, size: 22),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Text(
                            'App Text Size',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF2ECC71).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            settings.textScaleLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: sectionHeaderColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: settings.textScaleIndex.toDouble(),
                      min: 0,
                      max: 2,
                      divisions: 2,
                      activeColor: const Color(0xFF2ECC71),
                      label: settings.textScaleLabel,
                      onChanged: (val) {
                        settings.setTextScaleIndex(val.round());
                      },
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Small', style: TextStyle(fontSize: 12)),
                          Text('Default', style: TextStyle(fontSize: 13)),
                          Text('Large', style: TextStyle(fontSize: 14)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 28),
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text(
                  'VoltCheck',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  'Appliance-Based kWh and Power Bill Calculator',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
