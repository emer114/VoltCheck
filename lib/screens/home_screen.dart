import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voltcheck/models/history.dart';
import 'package:voltcheck/screens/bill_breakdown_screen.dart';
import 'package:voltcheck/screens/calculation_screen.dart';
import 'package:voltcheck/screens/settings_screen.dart';
import 'package:voltcheck/services/app_settings.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<CalculationHistory> historyList = [];
  final Set<int> _selectedIndices = {};

  bool get _isSelectionMode => _selectedIndices.isNotEmpty;

  void _toggleSelection(int index) {
    setState(() {
      if (_selectedIndices.contains(index)) {
        _selectedIndices.remove(index);
      } else {
        _selectedIndices.add(index);
      }
    });
  }

  void _toggleSelectAll() {
    setState(() {
      if (_selectedIndices.length == historyList.length) {
        _selectedIndices.clear();
      } else {
        _selectedIndices
          ..clear()
          ..addAll(List.generate(historyList.length, (i) => i));
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedIndices.clear();
    });
  }

  Future<void> _confirmDeleteSelected() async {
    if (_selectedIndices.isEmpty) return;
    final count = _selectedIndices.length;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          count == 1 ? 'Delete history?' : 'Delete $count calculations?',
        ),
        content: Text(
          count == 1
              ? 'Are you sure you want to delete this calculation?'
              : 'Are you sure you want to delete the $count selected calculations?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final sortedDesc = _selectedIndices.toList()
        ..sort((a, b) => b.compareTo(a));
      setState(() {
        for (final idx in sortedDesc) {
          if (idx >= 0 && idx < historyList.length) {
            historyList.removeAt(idx);
          }
        }
        _selectedIndices.clear();
      });
      await _saveHistory();
    }
  }

  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? historyString = prefs.getString('saved_history');
      if (historyString != null && historyString.isNotEmpty) {
        final Iterable decoded = jsonDecode(historyString);
        final loaded = decoded
            .map((e) => CalculationHistory.fromJson(e as Map<String, dynamic>))
            .toList();
        if (mounted) {
          setState(() {
            historyList = loaded;
          });
        }
      }
    } catch (e) {
      debugPrint('Failed to load history: $e');
    }
  }

  Future<void> _saveHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String encodedData =
          jsonEncode(historyList.map((h) => h.toJson()).toList());
      await prefs.setString('saved_history', encodedData);
    } catch (e) {
      debugPrint('Failed to save history: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Widget _buildTwoLineMenuButton() {
    return IconButton(
      tooltip: 'Menu',
      onPressed: () => _scaffoldKey.currentState?.openDrawer(),
      icon: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 2.4,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: 15,
            height: 2.4,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final isDark = settings.isDarkMode;
        final currency = settings.currencySymbol;
        final allSelected = historyList.isNotEmpty &&
            _selectedIndices.length == historyList.length;

        return PopScope(
          canPop: !_isSelectionMode,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _isSelectionMode) {
              _clearSelection();
            }
          },
          child: Scaffold(
            key: _scaffoldKey,
            drawer: _isSelectionMode
                ? null
                : Drawer(
                    child: SafeArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                            child: Row(
                              children: [
                                Image.asset(
                                  'lib/assets/voltcheck-symbol.png',
                                  height: 30,
                                  fit: BoxFit.contain,
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'VoltCheck',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.bolt,
                              color: Color(0xFF2ECC71),
                            ),
                            title: const Text('New Estimation'),
                            onTap: () async {
                              Navigator.pop(context);
                              final result =
                                  await Navigator.push<CalculationHistory>(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const CalculationScreen(),
                                ),
                              );
                              if (result != null) {
                                setState(() {
                                  historyList.insert(0, result);
                                });
                                await _saveHistory();
                              }
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.settings_outlined),
                            title: const Text('Settings'),
                            subtitle: Text(
                              '${settings.isDarkMode ? "Dark" : "Light"} • ${settings.currencyCode} • ${settings.textScaleLabel}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SettingsScreen(),
                                ),
                              );
                            },
                          ),
                          const Spacer(),
                          const Divider(),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              'Default Rate: $currency${settings.defaultRate.toStringAsFixed(2)}/kWh',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            appBar: _isSelectionMode
                ? AppBar(
                    leading: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      tooltip: 'Cancel selection',
                      onPressed: _clearSelection,
                    ),
                    title: Text(
                      '${_selectedIndices.length} selected',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    backgroundColor: isDark
                        ? const Color(0xFF1F2933)
                        : const Color(0xFF1B5E20),
                    actions: [
                      IconButton(
                        icon: Icon(
                          allSelected
                              ? Icons.deselect
                              : Icons.select_all,
                          color: Colors.white,
                        ),
                        tooltip: allSelected ? 'Deselect All' : 'Select All',
                        onPressed: _toggleSelectAll,
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                        ),
                        tooltip: 'Delete selected',
                        onPressed: _confirmDeleteSelected,
                      ),
                    ],
                  )
                : AppBar(
                    leading: _buildTwoLineMenuButton(),
                    title: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'lib/assets/voltcheck-symbol.png',
                          fit: BoxFit.contain,
                          height: 32,
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'VoltCheck',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    backgroundColor: isDark
                        ? const Color(0xFF14181C)
                        : const Color(0xFF2ECC71),
                    centerTitle: true,
                  ),
            body: historyList.isEmpty
                ? const Center(child: Text("No history yet. Tap + to start!"))
                : ListView.builder(
                    itemCount: historyList.length,
                    itemBuilder: (context, index) {
                      final item = historyList[index];
                      final isSelected = _selectedIndices.contains(index);

                      return Card(
                        color: isSelected
                            ? (isDark
                                ? const Color(0xFF1E3326)
                                : const Color(0xFFE8F5E9))
                            : (isDark ? const Color(0xFF1A1F24) : null),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: isSelected
                              ? const BorderSide(
                                  color: Color(0xFF2ECC71),
                                  width: 1.8,
                                )
                              : BorderSide.none,
                        ),
                        margin: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 8,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onLongPress: () => _toggleSelection(index),
                          onTap: () {
                            if (_isSelectionMode) {
                              _toggleSelection(index);
                              return;
                            }
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BillBreakdownScreen(
                                  title: item.title.toUpperCase(),
                                  periodLabel: item.dateRangeText,
                                  days: item.days,
                                  rate: item.rate,
                                  appliances: item.appliances,
                                  totalKWh: item.totalKWh,
                                  totalBill: item.totalBill,
                                  showSaveButton: false,
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    if (_isSelectionMode) ...[
                                      Icon(
                                        isSelected
                                            ? Icons.check_circle
                                            : Icons.radio_button_unchecked,
                                        color: isSelected
                                            ? const Color(0xFF2ECC71)
                                            : Colors.grey,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 10),
                                    ],
                                    Expanded(
                                      child: Text(
                                        item.title.toUpperCase(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "${item.createdAt.day}/${item.createdAt.month}",
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(thickness: 1, color: Colors.green),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Appliances: ${item.applianceCount}",
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            "Period: ${item.dateRangeText}",
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          "${item.totalKWh.toStringAsFixed(2)} kWh",
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green,
                                          ),
                                        ),
                                        Text(
                                          "$currency${item.totalBill.toStringAsFixed(2)}",
                                          style: const TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
            floatingActionButton: _isSelectionMode
                ? null
                : FloatingActionButton(
                    onPressed: () async {
                      final result = await Navigator.push<CalculationHistory>(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CalculationScreen(),
                        ),
                      );

                      if (result != null) {
                        setState(() {
                          historyList.insert(0, result);
                        });
                        await _saveHistory();
                      }
                    },
                    backgroundColor: const Color(0xFF2ECC71),
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
          ),
        );
      },
    );
  }
}