import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CartProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<CartItem> _items = [];
  List<CartItem> get items => _items;

  String? _userId;
  StreamSubscription<User?>? _authSubscription;

  // 2. ADD this new EMPTY constructor.
  CartProvider() {
    if (kDebugMode) debugPrint('CartProvider created.');
    // Start listening to auth changes immediately so cart sync works.
    initializeAuthListener();
  }

  // 3. ADD this new PUBLIC method. We moved all the logic here.
  void initializeAuthListener() {
    if (kDebugMode) debugPrint('CartProvider auth listener initialized');
    _authSubscription = _auth.authStateChanges().listen((User? user) {
      if (user == null) {
        if (kDebugMode) debugPrint('User logged out, clearing cart.');
        _userId = null;
        _items = [];
      } else {
        if (kDebugMode) debugPrint('User logged in: ${user.uid}. Fetching cart...');
        _userId = user.uid;
        _fetchCart();
      }
      notifyListeners();
    });
  }
  // --- THIS IS THE GETTERS SECTION ---
  
  // 1. RENAME 'totalPrice' to 'subtotal'
  //    This is the total price *before* tax.
  double get subtotal {
    double total = 0.0;
    for (var item in _items) {
      total += (item.price * item.quantity);
    }
    return total;
  }

  // 2. ADD this new getter for VAT (12%)
  double get vat {
    return subtotal * 0.12; // 12% of the subtotal
  }
  
  // 3. ADD this new getter for the FINAL total
  double get totalPriceWithVat {
    return subtotal + vat;
  }
  
  // 4. We can leave the old 'totalPrice' getter for now,
  //    or delete it. Let's update 'itemCount' to be cleaner:
  int get itemCount {
    // This 'fold' is a cleaner way to sum a list.
    return _items.fold(0, (total, item) => total + item.quantity);
  }

  Future<void> _fetchCart() async {
    if (_userId == null) return;
    try {
      final doc = await _firestore.collection('userCarts').doc(_userId).get();
      if (doc.exists) {
        final data = doc.data();
        if (data != null && data['cartItems'] != null) {
          final List<dynamic> cartData = data['cartItems'];
          _items = cartData.map((e) => CartItem.fromJson(Map<String, dynamic>.from(e))).toList();
        } else {
          _items = [];
        }
      } else {
        _items = [];
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Error fetching cart: $e');
      _items = [];
    }
    notifyListeners();
  }

  Future<void> _saveCart() async {
    if (_userId == null) return;
    try {
      final cartData = _items.map((it) => it.toJson()).toList();
      await _firestore.collection('userCarts').doc(_userId).set({'cartItems': cartData});
    } catch (e) {
      if (kDebugMode) debugPrint('Error saving cart: $e');
    }
  }

    // 1. THIS IS THE OLD FUNCTION:
  // void addItem(String id, String name, double price) { ... }

  // 2. THIS IS THE NEW, UPDATED FUNCTION:
  void addItem(String id, String name, double price, int quantity) {
    // 3. Check if the item is already in the cart
    var index = _items.indexWhere((item) => item.id == id);

    if (index != -1) {
      // 4. If YES: Add the new quantity to the existing quantity
      _items[index].quantity += quantity;
    } else {
      // 5. If NO: Add the item with the specified quantity
      _items.add(CartItem(
        id: id,
        name: name,
        price: price,
        quantity: quantity, // Use the quantity from the parameter
      ));
    }

    _saveCart(); // This is the same
    notifyListeners(); // This is the same
  }

  /// Remove an item completely from the cart by id.
  void removeItem(String id) {
    _items.removeWhere((item) => item.id == id);
    _saveCart();
    notifyListeners();
  }
 // ... (removeItem and all other functions are unchanged)

  Future<void> clearCart() async {
    _items = [];
    notifyListeners();
    if (_userId != null) {
      try {
        await _firestore.collection('userCarts').doc(_userId).set({'cartItems': []});
      } catch (e) {
        if (kDebugMode) debugPrint('Error clearing Firestore cart: $e');
      }
    }
  }

    Future<void> placeOrder() async {
    if (_userId == null || _items.isEmpty) {
      throw Exception('Cart is empty or user is not logged in.');
    }

    try {
      final List<Map<String, dynamic>> cartData = 
          _items.map((item) => item.toJson()).toList();
      
      // 1. --- THIS IS THE CHANGE ---
      //    Get all our new calculated values
      final double sub = subtotal;
      final double v = vat;
      final double total = totalPriceWithVat;
      final int count = itemCount;

      // 2. Update the data we save to Firestore
      await _firestore.collection('orders').add({
        'userId': _userId,
        'items': cartData,
        'subtotal': sub,       // 3. ADD THIS
        'vat': v,            // 4. ADD THIS
        'totalPrice': total,   // 5. This is now the VAT-inclusive price
        'itemCount': count,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
      // --- END OF CHANGE ---

    } catch (e) {
      if (kDebugMode) debugPrint('Error placing order: $e');
      rethrow;
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}

class CartItem {
  final String id;
  final String name;
  final double price;
  int quantity;

  CartItem({required this.id, required this.name, required this.price, this.quantity = 1});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'price': price, 'quantity': quantity};

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        id: json['id'] as String,
        name: json['name'] as String,
        price: (json['price'] as num).toDouble(),
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      );
}