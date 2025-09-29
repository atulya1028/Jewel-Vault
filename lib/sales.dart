import 'package:flutter/material.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final TextEditingController billNumberController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController customerNameController = TextEditingController();
  final TextEditingController itemController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController rateController = TextEditingController();
  final TextEditingController makingChargeController = TextEditingController();
  final TextEditingController profitController = TextEditingController();
  final TextEditingController totalAmountController = TextEditingController();
  final TextEditingController gstAmountController = TextEditingController();
  final TextEditingController grandTotalController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Add Sales'),
        backgroundColor: Colors.transparent,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTextField('Bill Number', billNumberController),
            _buildTextField('Date (DD/MM/YYYY)', dateController),
            _buildTextField('Customer Name', customerNameController),
            const SizedBox(height: 16),
            _buildTextField('Item Name', itemController),
            _buildTextField('Weight (in gms)', weightController),
            _buildTextField('Rate (₹ per gm)', rateController),
            _buildTextField('Making Charges (₹)', makingChargeController),
            _buildTextField('Profit (₹)', profitController),
            const Divider(height: 32),
            _buildTextField('Total Amount (Manual)', totalAmountController),
            _buildTextField('GST Amount (Manual)', gstAmountController),
            _buildTextField('Grand Total (Manual)', grandTotalController),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                // Save logic (if required)
              },
              child: const Text('Save Sale'),
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.black45,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(
                    color: Colors.blueGrey,
                    width: 1
                  )
                )
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: BorderSide(color: Colors.blueGrey,width: 0)
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: BorderSide(color: Colors.blueGrey,width: 0)
          ),
        ),
      ),
    );
  }
}
