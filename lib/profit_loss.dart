import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfitLossScreen extends StatelessWidget {
  const ProfitLossScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profit & Loss')),
        body: const Center(child: Text('User not logged in.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profit & Loss')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('sales')
            .orderBy('date', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text('No sales data found.'));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;

              return ListTile(
                title: Text('${data['item']} (${data['category']})'),
                subtitle: Text(
                  'Qty: ${data['quantity']} | Weight: ${data['weight'].toStringAsFixed(2)}g | '
                      'Profit: ${formatter.format(data['profit'])} | '
                      'Cost Price: ${formatter.format(data['cost_price_used'])} | '
                      'Selling Price: ${formatter.format(data['selling_price'])} | '
                      'GST (Material): ${formatter.format(data['gst_material'])} | '
                      'GST (Making): ${formatter.format(data['gst_making'])} | '
                      'Total Selling: ${formatter.format(data['total_selling'])}',
                ),
              );
            },
          );
        },
      ),
    );
  }
}