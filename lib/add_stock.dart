import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AddStockScreen extends StatefulWidget {
  const AddStockScreen({super.key});

  @override
  State<AddStockScreen> createState() => _AddStockScreenState();
}

class _AddStockScreenState extends State<AddStockScreen> {
  String? selectedCategory;
  String? selectedItem;
  String? selectedMetal;
  String? selectedMetalColor;
  String? selectedStoneType;

  // controllers
  final TextEditingController skuController = TextEditingController();
  final TextEditingController gwtController = TextEditingController();
  final TextEditingController nwtController = TextEditingController();
  final TextEditingController diaWtController = TextEditingController();
  final TextEditingController stoneWtController = TextEditingController();
  final TextEditingController diamondQualityController = TextEditingController();
  final TextEditingController costController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();

  bool _isSaving = false;

  final List<String> categories = ['Gold', 'Silver', 'Diamond', 'Gemstone'];
  final List<String> items = [
    'Rings',
    'Earrings',
    'Pendants',
    'Chains',
    'Necklace',
    'Sets',
    'Bracelets',
    'Bangles'
  ];
  final List<String> metals = ['9K', '10K', '14K', '18K'];
  final List<String> metalColors = ['Yellow', 'White', 'Rose'];
  final List<String> stones = ['Diamond', 'Gemstone', 'Others'];

  @override
  void dispose() {
    skuController.dispose();
    gwtController.dispose();
    nwtController.dispose();
    diaWtController.dispose();
    stoneWtController.dispose();
    diamondQualityController.dispose();
    costController.dispose();
    quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Stock'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category
            _buildDropdown('Category', categories, selectedCategory, (val) {
              setState(() => selectedCategory = val);
            }),

            // Item
            _buildDropdown('Item', items, selectedItem, (val) {
              setState(() => selectedItem = val);
            }),

            // SKU (right after Item dropdown as requested)
            _buildTextField('SKU', skuController, textInputType: TextInputType.text),

            // Quantity
            _buildTextField('Quantity (integer)', quantityController,
                hint: 'e.g. 1', textInputType: TextInputType.number),

            // Metal
            _buildDropdown('Metal', metals, selectedMetal, (val) {
              setState(() => selectedMetal = val);
            }),

            // Metal Color
            _buildDropdown('Metal Color', metalColors, selectedMetalColor, (val) {
              setState(() => selectedMetalColor = val);
            }),

            // Stones
            _buildDropdown('Stone Type', stones, selectedStoneType, (val) {
              setState(() => selectedStoneType = val);
            }),

            const SizedBox(height: 16),

            // Weight fields
            _buildTextField('Gross Weight (g)', gwtController, textInputType: TextInputType.number),
            _buildTextField('Net Weight (g)', nwtController, textInputType: TextInputType.number),
            _buildTextField('Diamond Weight (ct)', diaWtController, textInputType: TextInputType.number),
            _buildTextField('Stone Weight (g)', stoneWtController, textInputType: TextInputType.number),
            _buildTextField('Diamond Quality', diamondQualityController),

            const SizedBox(height: 16),

            // Cost
            _buildTextField('Cost (Metal + Stone + Making)', costController,
                hint: 'e.g. 1234.50', textInputType: TextInputType.number),

            const SizedBox(height: 16),
            const Text('GST 3%', style: TextStyle(fontWeight: FontWeight.bold)),

            const SizedBox(height: 32),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.black45,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                        side: BorderSide(color: Colors.blueGrey, width: 1))),
                onPressed: _isSaving ? null : _handleSave,
                child: _isSaving
                    ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                  child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                )
                    : const Text('Save Stock'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(
      String label,
      List<String> options,
      String? selectedValue,
      ValueChanged<String?> onChanged,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: label,
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5),
              borderSide: BorderSide(color: Colors.blueGrey, width: 0)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5),
              borderSide: BorderSide(color: Colors.blueGrey, width: 0)),
        ),
        value: selectedValue,
        items: options.map((opt) => DropdownMenuItem(value: opt, child: Text(opt))).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {String? hint, TextInputType? textInputType}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        keyboardType: textInputType,
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          labelText: label,
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5),
              borderSide: BorderSide(color: Colors.blueGrey, width: 0)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5),
              borderSide: BorderSide(color: Colors.blueGrey, width: 0)),
        ),
      ),
    );
  }

  Future<void> _handleSave() async {
    // Basic client-side validation to match your Firestore rules
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showSnack('You must be logged in to add stock.');
      return;
    }

    // Validate selected fields
    final name = selectedItem;
    final category = selectedCategory;
    final sku = skuController.text.trim();

    if (name == null || name.isEmpty) {
      _showSnack('Please select an Item.');
      return;
    }
    if (category == null || category.isEmpty) {
      _showSnack('Please select a Category.');
      return;
    }
    if (!['Gold', 'Silver', 'Diamond', 'Gemstone'].contains(category)) {
      _showSnack('Category must be one of Gold / Silver / Diamond / Gemstone.');
      return;
    }
    if (sku.isEmpty) {
      _showSnack('Please enter SKU.');
      return;
    }

    // Parse numeric fields
    final int? quantity = int.tryParse(quantityController.text.trim());
    if (quantity == null || quantity < 0) {
      _showSnack('Enter a valid integer quantity (>= 0).');
      return;
    }

    final double? costPrice = double.tryParse(costController.text.trim());
    if (costPrice == null || costPrice < 0) {
      _showSnack('Enter a valid cost price (>= 0).');
      return;
    }

    // Use Net Weight (nwtController) as the weight to store (you can change to gwt/diaWt as needed)
    final double? weight = double.tryParse(nwtController.text.trim());
    if (weight == null || weight < 0) {
      _showSnack('Enter a valid weight (>= 0) in Net Weight field.');
      return;
    }

    // prepare data for Firestore to match your rules
    final data = {
      'name': name,
      'quantity': quantity,
      'cost_price': costPrice,
      'weight': weight,
      'category': category,
      'sku': sku,
      // extra helpful fields (optional)
      'metal': selectedMetal,
      'metal_color': selectedMetalColor,
      'stone_type': selectedStoneType,
      'gross_weight': _tryParseDouble(gwtController.text),
      'diamond_weight': _tryParseDouble(diaWtController.text),
      'stone_weight': _tryParseDouble(stoneWtController.text),
      'diamond_quality': diamondQualityController.text.trim(),
      'created_at': FieldValue.serverTimestamp(),
    };

    setState(() => _isSaving = true);

    try {
      final inventoryRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('inventory');

      await inventoryRef.add(data);
      _showSnack('Stock saved successfully.');
      _clearForm();
    } on FirebaseException catch (e) {
      _showSnack('Failed to save: ${e.message ?? e.code}');
    } catch (e) {
      _showSnack('An unexpected error occurred.');
    } finally {
      setState(() => _isSaving = false);
    }
  }

  double? _tryParseDouble(String? s) {
    if (s == null) return null;
    return double.tryParse(s.trim());
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _clearForm() {
    skuController.clear();
    gwtController.clear();
    nwtController.clear();
    diaWtController.clear();
    stoneWtController.clear();
    diamondQualityController.clear();
    costController.clear();
    quantityController.clear();
    setState(() {
      selectedCategory = null;
      selectedItem = null;
      selectedMetal = null;
      selectedMetalColor = null;
      selectedStoneType = null;
    });
  }
}
