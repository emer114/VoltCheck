import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:voltcheck/models/appliance.dart';
import 'package:voltcheck/models/history.dart';
import 'package:voltcheck/screens/bill_breakdown_screen.dart';
import 'package:voltcheck/services/app_settings.dart';
import 'package:voltcheck/services/appliance_classifier.dart';

class CalculationScreen extends StatefulWidget {
  const CalculationScreen({super.key});

  @override
  State<CalculationScreen> createState() => _CalculationScreenState();
}

class _CalculationScreenState extends State<CalculationScreen> {
  List<Appliance> myAppliances = [];
  final Set<int> _selectedIndices = {};
  final TextEditingController rateController = TextEditingController(
    text: AppSettings.instance.defaultRate.toStringAsFixed(2),
  );
  DateTime? startDate;
  DateTime? endDate;
  int calculatedDays = 30;
  bool _dateError = false;
  bool _rateError = false;
  String screenTitle = "MY ESTIMATION";
  OverlayEntry? _activeBanner;

  bool get _isSelectionMode => _selectedIndices.isNotEmpty;

  @override
  void dispose() {
    _activeBanner?.remove();
    rateController.dispose();
    super.dispose();
  }

  String _formatMonthToMonthPeriod(DateTime? start, DateTime? end, int days) {
    if (start == null || end == null) {
      return "$days ${days == 1 ? 'Day' : 'Days'}";
    }
    const months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ];
    final startStr = "${months[start.month - 1]} ${start.day}, ${start.year}";
    final endStr = "${months[end.month - 1]} ${end.day}, ${end.year}";
    return "$startStr - $endStr ($days ${days == 1 ? 'Day' : 'Days'})";
  }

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

  void _showTopOverlayNotice(String message, {IconData icon = Icons.wifi_off}) {
    _activeBanner?.remove();
    _activeBanner = null;

    final overlay = Overlay.of(context, rootOverlay: true);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (ctx) => Positioned(
        top: MediaQuery.of(ctx).padding.top + 12,
        left: 16,
        right: 16,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.amberAccent, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    if (_activeBanner == entry) {
                      entry.remove();
                      _activeBanner = null;
                    }
                  },
                  child: const Icon(Icons.close, color: Colors.white70, size: 18),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    _activeBanner = entry;
    overlay.insert(entry);

    Future.delayed(const Duration(seconds: 4), () {
      if (_activeBanner == entry) {
        entry.remove();
        _activeBanner = null;
      }
    });
  }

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
      if (_selectedIndices.length == myAppliances.length) {
        _selectedIndices.clear();
      } else {
        _selectedIndices
          ..clear()
          ..addAll(List.generate(myAppliances.length, (i) => i));
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedIndices.clear();
    });
  }

  void _deleteSelectedAppliances() {
    if (_selectedIndices.isEmpty) return;
    final sortedDesc = _selectedIndices.toList()
      ..sort((a, b) => b.compareTo(a));
    setState(() {
      for (final idx in sortedDesc) {
        if (idx >= 0 && idx < myAppliances.length) {
          myAppliances.removeAt(idx);
        }
      }
      _selectedIndices.clear();
    });
  }

  void _editTitle() {
    final titleController = TextEditingController(text: screenTitle);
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
                  screenTitle = titleController.text.trim().isEmpty
                      ? screenTitle
                      : titleController.text.trim();
                });
                Navigator.pop(context);
              },
              child: const Text("SAVE"),
            ),
          ],
        );
      },
    ).then((_) {
      Future.delayed(const Duration(milliseconds: 300), () {
        titleController.dispose();
      });
    });
  }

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
        _dateError = false;
      });
    }
  }

  Future<bool> _hasInternetConnection() async {
    try {
      final result =
          await InternetAddress.lookup('generativelanguage.googleapis.com')
              .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    } catch (_) {
      return false;
    }
  }

  void _showAddApplianceDialog() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final wattsController = TextEditingController();
    final picker = ImagePicker();
    final bool isDarkSheet = Theme.of(context).brightness == Brightness.dark;

    double watts = 0;
    double usageValue = 4;
    bool isMinutesMode = false;
    int qty = 1;
    bool isScanning = false;

    Future<void> handleScan(StateSetter setStateInSheet) async {
      setStateInSheet(() => isScanning = true);

      final online = await _hasInternetConnection();
      if (!online) {
        if (mounted) {
          setStateInSheet(() => isScanning = false);
          _showTopOverlayNotice(
            "No internet connection. Connect to Wi-Fi/Data to scan, or enter the appliance details manually.",
            icon: Icons.wifi_off,
          );
        }
        return;
      }

      final classifier = ApplianceClassifier();
      try {
        final XFile? picked = await picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 65,
          maxWidth: 640,
        );
        if (picked == null || !mounted) return;

        final imageFile = File(picked.path);
        final ClassificationResult? result =
            await classifier.classifyImage(imageFile);

        if (!mounted) return;

        final bool isNone = result == null ||
            result.rawLabel.toLowerCase() == 'none' ||
            result.rawLabel.toLowerCase() == 'background';
        final double confidencePercent = ((result?.confidence ?? 0.0) * 100);

        final bool? confirmed = await showDialog<bool>(
          context: context,
          builder: (resultContext) {
            return AlertDialog(
              title: const Text("Scan Result"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      imageFile,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isNone ? "No clear appliance detected" : result.displayName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (!isNone) ...[
                    const SizedBox(height: 4),
                    Text(
                      "Confidence: ${confidencePercent.toStringAsFixed(0)}%"
                      "${result.estimatedWatts != null && result.estimatedWatts! > 0 ? ' • Est. ${result.estimatedWatts}W' : ''}",
                      style: TextStyle(
                        fontSize: 12,
                        color: isDarkSheet ? Colors.grey[400] : Colors.grey[700],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    isNone
                        ? "Point the camera clearly at a household appliance and try again."
                        : "Is this what you're looking for?",
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(resultContext, false),
                  child: Text(isNone ? "Close" : "No"),
                ),
                if (!isNone)
                  ElevatedButton(
                    onPressed: () => Navigator.pop(resultContext, true),
                    child: const Text("Yes"),
                  ),
              ],
            );
          },
        );

        if (confirmed == true && result != null) {
          setStateInSheet(() {
            nameController.text = result.displayName;
            if (result.estimatedWatts != null && result.estimatedWatts! > 0) {
              watts = result.estimatedWatts!.toDouble();
              wattsController.text = result.estimatedWatts.toString();
            }
            final lower = result.rawLabel.toLowerCase();
            if (lower.contains('kettle') ||
                lower.contains('iron') ||
                lower.contains('microwave')) {
              isMinutesMode = true;
              usageValue = 15;
            }
          });
        }
      } on RateLimitException catch (e) {
        if (!mounted) return;
        _showTopOverlayNotice(
          e.toString(),
          icon: Icons.hourglass_bottom,
        );
      } on PlatformException catch (e) {
        if (!mounted) return;
        final isPermissionDenied =
            e.code.toLowerCase().contains('denied') ||
            e.code.toLowerCase().contains('permission');
        _showTopOverlayNotice(
          isPermissionDenied
              ? "Camera permission denied. Enable Camera access in App Settings to scan."
              : "Unable to open camera right now. Enter details manually.",
          icon: Icons.no_photography_outlined,
        );
      } on TimeoutException catch (_) {
        if (!mounted) return;
        _showTopOverlayNotice(
          "Scan timed out due to slow internet. Try again or enter details manually.",
          icon: Icons.wifi_off,
        );
      } on SocketException catch (_) {
        if (!mounted) return;
        _showTopOverlayNotice(
          "Connection lost during scan. Check your internet or enter details manually.",
          icon: Icons.wifi_off,
        );
      } catch (e) {
        if (!mounted) return;
        _showTopOverlayNotice(
          "Unable to scan right now. You can enter the appliance manually.",
          icon: Icons.error_outline,
        );
      } finally {
        classifier.dispose();
        if (mounted) {
          setStateInSheet(() => isScanning = false);
        }
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDarkSheet ? const Color(0xFF1A1F24) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(
          color: Colors.green.withValues(alpha: 0.45),
          width: 1.5,
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setStateInSheet) {
            const double minSlider = 1;
            final double maxSlider = isMinutesMode ? 59 : 24;
            final int divisions = isMinutesMode ? 58 : 23;

            final String unitLabel = isMinutesMode
                ? (usageValue.round() == 1 ? "min" : "mins")
                : (usageValue.round() == 1 ? "hr" : "hrs");

            final Color cardBoxColor =
                isDarkSheet ? const Color(0xFF232930) : Colors.grey.shade50;
            final Color cardBorderColor =
                isDarkSheet ? Colors.grey.shade700 : Colors.grey.shade300;
            final Color inputBorderColor =
                isDarkSheet ? Colors.grey.shade600 : Colors.grey.shade400;

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 12,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 5,
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.green.withValues(alpha: 0.35),
                              ),
                            ),
                            child: const Icon(
                              Icons.electrical_services,
                              color: Colors.green,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            "Add Appliance",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 22, thickness: 1),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: nameController,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                hintText: "Appliance Name (e.g. Fan)",
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                    color: inputBorderColor,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                    color: Colors.green,
                                    width: 1.8,
                                  ),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return "Please add an appliance name";
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.green.withValues(alpha: 0.45),
                              ),
                            ),
                            child: IconButton(
                              onPressed: isScanning
                                  ? null
                                  : () => handleScan(setStateInSheet),
                              icon: isScanning
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.center_focus_weak,
                                      color: Colors.green,
                                      size: 26,
                                    ),
                              tooltip: "Scan Appliance",
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: wattsController,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          hintText: "Watts (e.g. 60)",
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: inputBorderColor,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Colors.green,
                              width: 1.8,
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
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
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cardBoxColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: cardBorderColor,
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "Daily Usage:",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () {
                                    setStateInSheet(() {
                                      isMinutesMode = !isMinutesMode;
                                      usageValue = isMinutesMode ? 15 : 4;
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.green.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color:
                                            Colors.green.withValues(alpha: 0.5),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          "hrs",
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: !isMinutesMode
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                            color: !isMinutesMode
                                                ? (isDarkSheet
                                                    ? Colors.greenAccent
                                                    : Colors.green[800])
                                                : Colors.grey[500],
                                          ),
                                        ),
                                        const Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 4,
                                          ),
                                          child: Icon(
                                            Icons.swap_horiz,
                                            size: 16,
                                            color: Colors.green,
                                          ),
                                        ),
                                        Text(
                                          "min",
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: isMinutesMode
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                            color: isMinutesMode
                                                ? (isDarkSheet
                                                    ? Colors.greenAccent
                                                    : Colors.green[800])
                                                : Colors.grey[500],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Slider(
                              value: usageValue.clamp(minSlider, maxSlider),
                              min: minSlider,
                              max: maxSlider,
                              divisions: divisions,
                              label: "${usageValue.round()} $unitLabel",
                              activeColor: Colors.green,
                              onChanged: (double newValue) {
                                setStateInSheet(() {
                                  usageValue = newValue;
                                });
                              },
                            ),
                            Text(
                              "${usageValue.round()} $unitLabel",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: cardBoxColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: cardBorderColor,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Quantity:",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    setStateInSheet(() {
                                      if (qty > 1) qty--;
                                    });
                                  },
                                  icon: const Icon(
                                    Icons.remove_circle_outline,
                                    color: Colors.green,
                                  ),
                                ),
                                Text(
                                  "$qty",
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    setStateInSheet(() {
                                      qty++;
                                    });
                                  },
                                  icon: const Icon(
                                    Icons.add_circle_outline,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: inputBorderColor),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                              onPressed: () => Navigator.pop(sheetContext),
                              child: const Text("Cancel"),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                              onPressed: () {
                                if (formKey.currentState!.validate()) {
                                  final double finalHoursPerDay = isMinutesMode
                                      ? (usageValue / 60.0)
                                      : usageValue;
                                  final newAppliance = Appliance(
                                    name: nameController.text.trim(),
                                    watts: watts,
                                    hoursPerDay: finalHoursPerDay,
                                    quantity: qty,
                                  );

                                  Navigator.pop(sheetContext);
                                  WidgetsBinding.instance
                                      .addPostFrameCallback((_) {
                                    if (mounted) {
                                      setState(() {
                                        myAppliances.add(newAppliance);
                                      });
                                    }
                                  });
                                }
                              },
                              child: const Text(
                                "Add",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 350), () {
        nameController.dispose();
        wattsController.dispose();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allSelected = myAppliances.isNotEmpty &&
        _selectedIndices.length == myAppliances.length;

    return PopScope(
      canPop: !_isSelectionMode,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isSelectionMode) {
          _clearSelection();
        }
      },
      child: Scaffold(
        appBar: _isSelectionMode
            ? AppBar(
                leading: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  tooltip: 'Cancel selection',
                  onPressed: _clearSelection,
                ),
                title: Text(
                  '${_selectedIndices.length} selected',
                  style: const TextStyle(color: Colors.white),
                ),
                backgroundColor: isDark
                    ? const Color(0xFF1F2933)
                    : const Color(0xFF1B5E20),
                actions: [
                  IconButton(
                    icon: Icon(
                      allSelected ? Icons.deselect : Icons.select_all,
                      color: Colors.white,
                    ),
                    tooltip: allSelected ? 'Deselect All' : 'Select All',
                    onPressed: _toggleSelectAll,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.white),
                    tooltip: 'Delete selected',
                    onPressed: _deleteSelectedAppliances,
                  ),
                ],
              )
            : AppBar(
                title: Text(screenTitle),
                backgroundColor:
                    isDark ? const Color(0xFF14181C) : Colors.green,
                foregroundColor: Colors.white,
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
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  TextField(
                    controller: rateController,
                    onChanged: (value) {
                      if (_rateError) {
                        final parsed = double.tryParse(value.trim());
                        if (parsed != null && parsed > 0) {
                          setState(() => _rateError = false);
                        }
                      }
                    },
                    decoration: InputDecoration(
                      labelText:
                          "Rate (${AppSettings.instance.currencySymbol}/kWh)",
                      errorText: _rateError
                          ? "Enter a valid rate greater than 0"
                          : null,
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: _pickDateRange,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: "Billing Period (Date Range)",
                        labelStyle: TextStyle(
                          color: _dateError ? Colors.red : null,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: _dateError ? Colors.red : Colors.grey,
                            width: _dateError ? 1.5 : 1.0,
                          ),
                        ),
                        border: const OutlineInputBorder(),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            startDate == null || endDate == null
                                ? ""
                                : "${startDate!.month}/${startDate!.day}/${startDate!.year} - ${endDate!.month}/${endDate!.day}/${endDate!.year}",
                          ),
                          Icon(
                            Icons.calendar_today,
                            color: _dateError ? Colors.red : Colors.green,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: myAppliances.isEmpty
                  ? const Center(
                      child: Text("Your list is empty. Add an appliance!"),
                    )
                  : ListView.builder(
                      itemCount: myAppliances.length,
                      itemBuilder: (context, index) {
                        final app = myAppliances[index];
                        final isSelected = _selectedIndices.contains(index);

                        return ListTile(
                          selected: isSelected,
                          selectedTileColor: isDark
                              ? const Color(0xFF1E3326)
                              : const Color(0xFFE8F5E9),
                          onLongPress: () => _toggleSelection(index),
                          onTap: _isSelectionMode
                              ? () => _toggleSelection(index)
                              : null,
                          leading: _isSelectionMode
                              ? Icon(
                                  isSelected
                                      ? Icons.check_circle
                                      : Icons.radio_button_unchecked,
                                  color: isSelected
                                      ? const Color(0xFF2ECC71)
                                      : Colors.grey,
                                )
                              : null,
                          title: Text(
                            app.quantity > 1
                                ? "${app.name} (×${app.quantity})"
                                : app.name,
                          ),
                          subtitle: Text(
                            "${app.watts}W | ${_formatDailyDuration(app.hoursPerDay)}",
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
        floatingActionButton: _isSelectionMode
            ? null
            : FloatingActionButton(
                onPressed: _showAddApplianceDialog,
                backgroundColor: Colors.green,
                child: const Icon(Icons.add_to_photos, color: Colors.white),
              ),
        bottomNavigationBar: _isSelectionMode
            ? null
            : Container(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: myAppliances.isEmpty
                      ? null
                      : () async {
                          final double? parsedRate =
                              double.tryParse(rateController.text.trim());
                          final bool isRateInvalid =
                              parsedRate == null || parsedRate <= 0;
                          final bool isDateInvalid =
                              startDate == null || endDate == null;

                          if (isRateInvalid || isDateInvalid) {
                            setState(() {
                              _rateError = isRateInvalid;
                              _dateError = isDateInvalid;
                            });
                            return;
                          }

                          final double rate = parsedRate;
                          final int days = calculatedDays;
                          double grandTotalkWh = 0;
                          for (final app in myAppliances) {
                            grandTotalkWh += app.calculateKWH(days);
                          }
                          final double grandTotalBill = grandTotalkWh * rate;
                          final String periodLabel =
                              _formatMonthToMonthPeriod(startDate, endDate, days);

                          final savedHistory =
                              await Navigator.push<CalculationHistory>(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BillBreakdownScreen(
                                title: screenTitle,
                                periodLabel: periodLabel,
                                days: days,
                                rate: rate,
                                appliances: List<Appliance>.from(myAppliances),
                                totalKWh: grandTotalkWh,
                                totalBill: grandTotalBill,
                                showSaveButton: true,
                              ),
                            ),
                          );

                          if (savedHistory != null && context.mounted) {
                            Navigator.pop(context, savedHistory);
                          }
                        },
                  child: const Text(
                    'CALCULATE TOTAL',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
      ),
    );
  }
}