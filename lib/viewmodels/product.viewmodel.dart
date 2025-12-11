import 'package:flutter/material.dart';
import '../models/product.model.dart';
import '../services/api.service.dart';

class ProductViewModel extends ChangeNotifier {
  List<Product> _products = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  final ApiService _apiService = ApiService();

  Future<void> fetchProducts() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _products = await _apiService.fetchProducts();
    } catch (e) {
      _errorMessage = 'Error al cargar: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 2. CREATE (Local)
  void addProduct(String title, double price) {
    final newProduct = Product(
      id: DateTime.now().millisecondsSinceEpoch,
      title: title,
      price: price,
      description: "Descripción local",
      image: "https://i.pravatar.cc/150?u=fake",
    );
    _products.insert(0, newProduct);
    notifyListeners();
  }

  // 3. UPDATE (Local)
  void updateProduct(int id, String newTitle, double newPrice) {
    final index = _products.indexWhere((p) => p.id == id);
    if (index != -1) {
      _products[index].title = newTitle;
      _products[index].price = newPrice;
      notifyListeners();
    }
  }

  // 4. DELETE (Local)
  void deleteProduct(int id) {
    _products.removeWhere((p) => p.id == id);
    notifyListeners();
  }
}