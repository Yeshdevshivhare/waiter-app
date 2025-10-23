import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Waiter App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: FoodDeliveryApp(),
    );
  }
}

class FoodItem {
  final String name;
  final double price;
  final String category;
  int quantity;

  FoodItem({
    required this.name,
    required this.price,
    required this.category,
    this.quantity = 0,
  });
}

class FoodDeliveryApp extends StatefulWidget {
  @override
  _FoodDeliveryAppState createState() => _FoodDeliveryAppState();
}

class _FoodDeliveryAppState extends State<FoodDeliveryApp> {
  int _currentIndex = 0;
  bool _isCollapsed = true; // sidebar initially hidden
  late List<FoodItem> _allFoods;

  @override
  void initState() {
    super.initState();
    _allFoods = [
      // Veg foods
      FoodItem(name: 'Veg Pizza', price: 100.0, category: 'Veg'),
      FoodItem(name: 'Veg Pasta', price: 150.0, category: 'Veg'),
      FoodItem(name: 'Veg Burger', price: 80.0, category: 'Veg'),
      // Non-Veg foods
      FoodItem(name: 'Chicken Pizza', price: 200.0, category: 'Non-Veg'),
      FoodItem(name: 'Chicken Biryani', price: 180.0, category: 'Non-Veg'),
      FoodItem(name: 'Fish Curry', price: 220.0, category: 'Non-Veg'),
      // Vegan foods
      FoodItem(name: 'Tofu Stir Fry', price: 120.0, category: 'Vegan'),
      FoodItem(name: 'Vegan Salad', price: 90.0, category: 'Vegan'),
      FoodItem(name: 'Quinoa Bowl', price: 140.0, category: 'Vegan'),
    ];
  }

  List<FoodItem> get _cartItems =>
      _allFoods.where((food) => food.quantity > 0).toList();

  double get _subtotal =>
      _cartItems.fold(0.0, (sum, item) => sum + (item.price * item.quantity));

  double get _gst => _subtotal * 0.18;

  double get _total => _subtotal + _gst;

  void _updateQuantity(FoodItem food, int newQuantity) {
    setState(() {
      food.quantity = newQuantity.clamp(0, 99); // limit between 0–99
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Food Delivery App"),
        actions: [
          IconButton(
            icon: Icon(_isCollapsed ? Icons.menu : Icons.close),
            onPressed: () {
              setState(() {
                _isCollapsed = !_isCollapsed;
              });
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Main Content (always full width)
          IndexedStack(
            index: _currentIndex,
            children: [
              _buildFoodSection('Veg'),
              _buildFoodSection('Non-Veg'),
              _buildFoodSection('Vegan'),
              _buildCartSection(),
            ],
          ),

          // Overlay Sidebar
          AnimatedPositioned(
            duration: Duration(milliseconds: 300),
            top: 0,
            bottom: 0,
            left: _isCollapsed ? -200 : 0, // slide in/out
            child: Container(
              width: 200,
              color: Colors.blue.shade50,
              child: Column(
                children: [
                  SizedBox(height: 40),
                  _buildSidebarItem(Icons.eco, "Veg", 0),
                  _buildSidebarItem(Icons.restaurant, "Non-Veg", 1),
                  _buildSidebarItem(Icons.spa, "Vegan", 2),
                  Divider(),
                  _buildSidebarItem(Icons.shopping_cart, "Cart", 3),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(IconData icon, String label, int index) {
    return InkWell(
      onTap: () {
        setState(() {
          _currentIndex = index;
          _isCollapsed = true; // auto-close sidebar after selection
        });
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
        child: Row(
          children: [
            Icon(icon, size: 24),
            SizedBox(width: 12),
            Text(label, style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodSection(String category) {
    final foods = _allFoods.where((f) => f.category == category).toList();
    return ListView.builder(
      padding: EdgeInsets.all(16.0),
      itemCount: foods.length,
      itemBuilder: (context, index) {
        final food = foods[index];
        return Card(
          margin: EdgeInsets.only(bottom: 16.0),
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(food.name,
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      Text("₹${food.price}",
                          style: TextStyle(fontSize: 16, color: Colors.green)),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () =>
                          _updateQuantity(food, food.quantity - 1),
                      icon: Icon(Icons.remove),
                    ),
                    Text('${food.quantity}',
                        style: TextStyle(fontSize: 18)),
                    IconButton(
                      onPressed: () =>
                          _updateQuantity(food, food.quantity + 1),
                      icon: Icon(Icons.add),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCartSection() {
    if (_cartItems.isEmpty) {
      return Center(child: Text("Your cart is empty"));
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.all(16.0),
            itemCount: _cartItems.length,
            itemBuilder: (context, index) {
              final item = _cartItems[index];
              return Card(
                margin: EdgeInsets.only(bottom: 16.0),
                child: ListTile(
                  title: Text(item.name),
                  subtitle: Text("₹${item.price} x ${item.quantity}"),
                  trailing: Text(
                      "₹${(item.price * item.quantity).toStringAsFixed(2)}"),
                  leading: IconButton(
                    icon: Icon(Icons.remove_circle),
                    onPressed: () => _updateQuantity(item, 0),
                  ),
                ),
              );
            },
          ),
        ),
        _buildBillSummary(),
      ],
    );
  }

  Widget _buildBillSummary() {
    return Container(
      padding: EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        border: Border(top: BorderSide(color: Colors.grey)),
      ),
      child: Column(
        children: [
          _buildBillRow("Subtotal", _subtotal),
          _buildBillRow("GST (18%)", _gst),
          Divider(),
          _buildBillRow("Total", _total, isBold: true),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: _showBillDialog,
            child: Text("View Detailed Bill"),
            style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50)),
          ),
        ],
      ),
    );
  }

  Widget _buildBillRow(String label, double amount, {bool isBold = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight:
                  isBold ? FontWeight.bold : FontWeight.normal)),
          Text("₹${amount.toStringAsFixed(2)}",
              style: TextStyle(
                  fontWeight:
                  isBold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  void _showBillDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Bill Breakdown"),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ..._cartItems.map((item) => Padding(
                padding: EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("${item.name} x ${item.quantity}"),
                    Text("₹${(item.price * item.quantity).toStringAsFixed(2)}"),
                  ],
                ),
              )),
              Divider(),
              _buildBillRow("Subtotal", _subtotal),
              _buildBillRow("GST (18%)", _gst),
              Divider(),
              _buildBillRow("Final Total", _total, isBold: true),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text("Close"),
          ),
        ],
      ),
    );
  }
}
