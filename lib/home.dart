import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  final List<_DashboardItem> items = const [
    _DashboardItem('Inventory', Icons.inventory, Colors.deepPurple, '/inventory'),
    _DashboardItem('Add Stock', Icons.add_box, Colors.green, '/add_stock'),
    _DashboardItem('Sales', Icons.bar_chart, Colors.orange, '/sales'),
    _DashboardItem('Profit & Loss', Icons.pie_chart, Colors.red, '/profit_loss'),
    _DashboardItem('Profit Chart', Icons.show_chart, Colors.blue, '/sales_chart'),
  ];

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jewellery Inventory Dashboard'),
        centerTitle: true,
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.blue),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 30, color: Colors.blue),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Welcome,',
                    style: TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                  Text(
                    user?.displayName ?? user?.email ?? 'User',
                    style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            _drawerItem('assets/images/dashboard.png', 'Dashboard', '/home'),
            _drawerItem('assets/images/products.png', 'Jewellery Inventory', '/inventory'),
            _drawerItem('assets/images/stock.png', 'Add Stock', '/add_stock'),
            _drawerItem('assets/images/sales_entry.png', 'Sales Entries', '/sales'),
            _drawerItem('assets/images/reports.png', 'Profit & Loss', '/profit_loss'),
            _drawerItem('assets/images/sales_analytics.png', 'Profit Chart', '/sales_chart'),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                itemCount: items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  childAspectRatio: 1.2,
                ),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return GestureDetector(
                    onTap: () => Navigator.pushNamed(context, item.route),
                    child: Container(
                      decoration: BoxDecoration(
                        color: item.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: item.color.withValues(alpha: 0.4)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(item.icon, size: 40, color: item.color),
                          const SizedBox(height: 10),
                          Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: item.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(String imagePath, String label, String route) {
    return ListTile(
      leading: Image.asset(imagePath, width: 40, height: 40),
      title: Text(label),
      onTap: () => Navigator.pushNamed(context, route),
    );
  }
}

class _DashboardItem {
  final String title;
  final IconData icon;
  final Color color;
  final String route;

  const _DashboardItem(this.title, this.icon, this.color, this.route);
}