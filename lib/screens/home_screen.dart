import 'package:flutter/material.dart';
import 'package:voltcheck/models/history.dart';
import 'package:voltcheck/screens/calculation_screen.dart';
import 'dart:convert'; // For jsonEncode/Decode
import 'package:shared_preferences/shared_preferences.dart'; // The storage tool

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<CalculationHistory> historyList = [];
  Future<void> _confirmDelete(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete history?'),
        content: const Text('Are you sure you want to delete this calculation?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      _deleteHistory(index);
    }
  }

void _deleteHistory(int index) {
  setState(() {
    historyList.removeAt(index); // This is the eraser!
  });
  _saveHistory();
}
Future<void> _loadHistory() async {
  final prefs = await SharedPreferences.getInstance();
  final String? historyString = prefs.getString('saved_history');
  if (historyString != null) {
    setState(() {
      Iterable decoded = jsonDecode(historyString);
      historyList = decoded.map((e) => CalculationHistory.fromJson(e)).toList();
    });
  }
}
Future<void> _saveHistory() async {
  final prefs = await SharedPreferences.getInstance();
  String encodedData = jsonEncode(historyList.map((h) => h.toJson()).toList());
  await prefs.setString('saved_history', encodedData);
}
  @override
  void initState() {
    super.initState();
    _loadHistory();
  }


  @override
Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'lib/assets/voltcheck-symbol.png',
              fit: BoxFit.contain,
              height: 32,
            ),
            const SizedBox(width: 10,),
            const Text('VoltCheck', style: TextStyle(fontWeight: FontWeight.bold,color:Colors.white),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF2ECC71),
        centerTitle: true, 
      ),
      
      body: historyList.isEmpty
      ? const Center(child: Text("No history yet. Tap + to start!"),)
      : ListView.builder(
        itemCount: historyList.length,

        itemBuilder: (context, index) {
  final item = historyList[index];
  return Card(
    margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
    child: Padding(
      padding: const EdgeInsets.all(15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. TOP ROW: Name and the Timestamp on the right
          Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.title.toUpperCase(), // Eto yung title na in-edit mo
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  "${item.createdAt.day}/${item.createdAt.month}", // Date sa kanan
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                  IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                  onPressed: 
                  () {
                    // Show a confirmation "Are you sure?" box
                    
                    _confirmDelete(index); 
                  },
                  
                ),
              ],
            ),
                    // 2. THE "GUHIT"
          const Divider(thickness: 1, color: Colors.green),

          // 3. NEW BOTTOM SECTION (Kaliwa at Kanan)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end, // I-pantay sa ilalim
            children: [
              // KALIWA: Details
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Appliances: ${item.applianceCount}",
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Period: ${item.dateRangeText}",
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),

              // KANAN: Big Result Numbers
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
                    "₱${item.totalBill.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontSize: 22, // Mas malaki para kitang-kita!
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
  );
      },
      ),

  floatingActionButton: FloatingActionButton(
  onPressed: ()async {
    // This tells the app: "Go to the Calculation Screen!"
  // setState(() {
  //   historyList.add(
  //     CalculationHistory(title: 'Sample - ${historyList.length + 1}', date: DateTime.now() , totalKWh: 12, totalBill: 1000)
  //   );
  // });
    
    final result = await Navigator.push<CalculationHistory>(
      context,
      MaterialPageRoute(builder: (context) => const CalculationScreen()),
    );

    // Pag may bumalik na result, i-save natin
    if (result !=null){
      setState(() {
        historyList.add(result);
      });
      _saveHistory();
    }
  },
  backgroundColor: const Color(0xFF2ECC71),
  child: const Icon(Icons.add, color: Colors.white),
    ),
    );
  }  
}
//