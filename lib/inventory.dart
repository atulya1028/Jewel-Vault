// inventory.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final Set<String> _selectedItemIds = {};
  User? _currentUser;
  String? _skuFilter; // current SKU filter (null => all)
  bool _isFirebaseInitialized = false;
  bool _isLoadingSkus = false;
  List<String> _skuList = [];

  @override
  void initState() {
    super.initState();
    _init(); // initialize firebase + auth + load skus
  }

  Future<void> _init() async {
    try {
      // initialize Firebase if not already
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
    } catch (e) {
      // If Firebase already initialized or fails, continue — auth calls may still work
    }

    _currentUser = FirebaseAuth.instance.currentUser;
    FirebaseAuth.instance.authStateChanges().listen((user) {
      setState(() {
        _currentUser = user;
      });
      // refresh SKUs when user changes
      _loadDistinctSkus();
    });

    // initial SKU load
    await _loadDistinctSkus();

    setState(() {
      _isFirebaseInitialized = true;
    });
  }

  Future<void> _loadDistinctSkus() async {
    setState(() {
      _isLoadingSkus = true;
    });
    final skus = await _fetchDistinctSkus();
    setState(() {
      _skuList = skus;
      _isLoadingSkus = false;
    });
  }

  Future<List<String>> _fetchDistinctSkus() async {
    if (_currentUser == null) return [];
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser!.uid)
          .collection('inventory')
          .get();

      final skus = snapshot.docs
          .map((d) {
        final m = d.data() as Map<String, dynamic>;
        final s = m['sku'];
        if (s == null) return null;
        return (s as String).trim();
      })
          .where((s) => s != null && s!.isNotEmpty)
          .map((s) => s!)
          .toSet()
          .toList();
      skus.sort();
      return skus;
    } catch (e) {
      // on any error return empty list
      return [];
    }
  }

  Future<void> _deleteSingleItem(String docId) async {
    if (_currentUser == null) {
      _showSnackBar('User not logged in.', Colors.red);
      return;
    }
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser!.uid)
          .collection('inventory')
          .doc(docId)
          .delete();
      _showSnackBar('Item deleted successfully!', Colors.green);
      setState(() {
        _selectedItemIds.remove(docId);
      });
    } catch (e) {
      _showSnackBar('Error deleting item: $e', Colors.red);
    }
  }

  Future<void> _deleteSelectedItems() async {
    if (_currentUser == null) {
      _showSnackBar('User not logged in.', Colors.red);
      return;
    }
    if (_selectedItemIds.isEmpty) {
      _showSnackBar('No items selected for deletion.', Colors.orange);
      return;
    }

    try {
      final WriteBatch batch = FirebaseFirestore.instance.batch();
      for (String docId in _selectedItemIds) {
        final docRef = FirebaseFirestore.instance
            .collection('users')
            .doc(_currentUser!.uid)
            .collection('inventory')
            .doc(docId);
        batch.delete(docRef);
      }
      await batch.commit();
      _showSnackBar('Selected items deleted successfully!', Colors.green);
      setState(() {
        _selectedItemIds.clear();
      });
    } catch (e) {
      _showSnackBar('Error deleting selected items: $e', Colors.red);
    }
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  Widget _buildSkuDropdown() {
    // show a small dropdown to choose SKU filter
    final items = <DropdownMenuItem<String?>>[
      const DropdownMenuItem<String?>(
        value: null,
        child: Text('All SKUs'),
      ),
      ..._skuList.map((s) => DropdownMenuItem<String?>(
        value: s,
        child: Text(s),
      )),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          const Text('Filter SKU:'),
          const SizedBox(width: 8),
          Expanded(
            child: _isLoadingSkus
                ? const SizedBox(height: 24, child: Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))))
                : DropdownButtonFormField<String?>(
              value: _skuFilter,
              items: items,
              onChanged: (value) {
                setState(() {
                  _skuFilter = value;
                });
              },
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Refresh SKUs',
            icon: const Icon(Icons.refresh),
            onPressed: () => _loadDistinctSkus(),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    if (!_isFirebaseInitialized) {
      // still initializing firebase
      return Scaffold(
        appBar: AppBar(title: Text('Jewel Vault')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Jewellery Inventory')),
        body: const Center(child: Text('User not logged in.')),
      );
    }

    // Build the stream, apply sku filter if present
    Stream<QuerySnapshot> inventoryStream;
    final collectionRef = FirebaseFirestore.instance
        .collection('users')
        .doc(_currentUser!.uid)
        .collection('inventory');

    if (_skuFilter != null && _skuFilter!.isNotEmpty) {
      inventoryStream = collectionRef.where('sku', isEqualTo: _skuFilter).snapshots();
    } else {
      inventoryStream = collectionRef.snapshots();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jewellery Inventory'),
        actions: [
          // select / deselect all toggle
          IconButton(
            icon: const Icon(Icons.select_all),
            tooltip: 'Toggle Select All',
            onPressed: () async {
              final snapshot = await collectionRef.get();
              setState(() {
                if (_selectedItemIds.length == snapshot.docs.length) {
                  _selectedItemIds.clear();
                } else {
                  _selectedItemIds.clear();
                  _selectedItemIds.addAll(snapshot.docs.map((doc) => doc.id));
                }
              });
            },
          ),
          if (_selectedItemIds.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_forever),
              onPressed: _deleteSelectedItems,
              tooltip: 'Delete Selected Items',
            ),
        ],
      ),
      body: Column(
        children: [
          // SKU filter dropdown placed right under AppBar
          _buildSkuDropdown(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: inventoryStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snapshot.data!.docs;

                if (docs.isEmpty) {
                  return const Center(child: Text('No inventory items found.'));
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final docId = doc.id;
                    final quantity = data['quantity'] as int? ?? 0;
                    final costPrice = (data['cost_price'] is int
                        ? (data['cost_price'] as int).toDouble()
                        : data['cost_price'] as double? ?? 0.0);
                    final weight = (data['weight'] is int ? (data['weight'] as int).toDouble() : data['weight'] as double? ?? 0.0);
                    final category = data['category'] as String? ?? 'Gold';
                    final sku = data['sku'] as String? ?? '';
                    final totalCost = quantity * costPrice * weight;

                    final isSelected = _selectedItemIds.contains(docId);

                    return ListTile(
                      leading: Checkbox(
                        value: isSelected,
                        onChanged: (bool? value) {
                          setState(() {
                            if (value == true) {
                              _selectedItemIds.add(docId);
                            } else {
                              _selectedItemIds.remove(docId);
                            }
                          });
                        },
                      ),
                      title: Text('${data['name']} ($category)'),
                      subtitle: Text(
                        'SKU: $sku | Qty: $quantity | Weight: ${weight.toStringAsFixed(2)}g | Cost Price: ${formatter.format(costPrice)} | Total Cost: ${formatter.format(totalCost)}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                '/edit_inventory',
                                arguments: {
                                  'docId': docId,
                                  'name': data['name'],
                                  'quantity': quantity,
                                  'cost_price': costPrice,
                                  'weight': weight,
                                  'category': category,
                                  'sku': sku, // pass sku to edit screen if needed
                                },
                              );
                            },
                            tooltip: 'Edit this item',
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteSingleItem(docId),
                            tooltip: 'Delete this item',
                          ),
                        ],
                      ),
                      onLongPress: () {
                        setState(() {
                          if (isSelected) {
                            _selectedItemIds.remove(docId);
                          } else {
                            _selectedItemIds.add(docId);
                          }
                        });
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
