import 'package:flutter/material.dart';
import 'package:voltcheck/models/history.dart';
import 'package:voltcheck/screens/AddAppliancesScreen.dart';
import 'package:voltcheck/screens/calculation_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<CalculationHistory> historyList = [];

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
            const Text('VoltCheck', style: TextStyle(fontWeight: FontWeight.bold,),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF2ECC71),
        centerTitle: true, 
      ),
      body: historyList.isEmpty
      ? const Center(child: Text("No history yet. Tap + to start!"))
      : ListView.builder(
        itemCount: historyList.length,
        
        itemBuilder:(context,index){
          final item = historyList[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.history,color:Colors.green),
              title: Text(item.title),
              subtitle: Text("KWh: ${item.totalKWh} | Bill: ₱${item.totalBill}"),
              trailing: Text ("${item.date.day}/${item.date.month}"),
              ),
            
          );


        } ),

    floatingActionButton: FloatingActionButton(
  onPressed: () {
    // This tells the app: "Go to the Calculation Screen!"
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CalculationScreen()),
    );
  },
  backgroundColor: const Color(0xFF2ECC71),
  child: const Icon(Icons.add, color: Colors.white),
),

    );
  }
}