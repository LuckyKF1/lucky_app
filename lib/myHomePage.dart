import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// -------------------- Model --------------------
class Product {
  final String id;
  final String name;
  final double price;

  Product({required this.id, required this.name, required this.price});

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'],
      name: json['proname'],
      price: (json['saleprice'] as num).toDouble(),
    );
  }
}

// -------------------- API Service --------------------
class ApiService {
  static const String baseUrl = 'http://10.0.2.2:3000/api'; // Android Emulator

  static Future<List<Product>> getProducts() async {
    final res = await http.get(Uri.parse('$baseUrl/product'));
    if (res.statusCode == 200) {
      final List data = json.decode(res.body);
      return data.map((e) => Product.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load products');
    }
  }

  static Future<void> addProduct(Map<String, dynamic> data) async {
    final res = await http.post(
      Uri.parse('$baseUrl/product'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Failed to add product');
    }
  }

  static Future<void> deleteProduct(String id) async {
    final res = await http.delete(Uri.parse('$baseUrl/product/$id'));
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Failed to delete product');
    }
  }
}

// -------------------- Flutter Widget --------------------
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<Product> _products = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.getProducts();
      setState(() {
        _products = data;
        _loading = false;
      });
    } catch (e) {
      print(e);
      setState(() => _loading = false);
    }
  }

  Future<void> _addProductDialog() async {
    TextEditingController nameController = TextEditingController();
    TextEditingController priceController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("ເພິ່ມສິນຄ້າ"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(hintText: "ປ້ອນຊື່ສິນຄ້າ"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(hintText: "ປ້ອນລາຄາ"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty &&
                  priceController.text.isNotEmpty) {
                final data = {
                  "proname": nameController.text,
                  "saleprice": double.tryParse(priceController.text) ?? 0
                };
                await ApiService.addProduct(data);
                await fetchProducts(); // รีโหลด
              }
              Navigator.of(context).pop();
            },
            child: const Text("ເພີ່ມ"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("ຍົກເລີກ"),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProduct(String id) async {
    await ApiService.deleteProduct(id);
    await fetchProducts(); // รีโหลด
  }

  Widget _buildGrid() {
    if (_products.isEmpty) {
      return const Center(child: Text("ຍັງບໍ່ມີຂໍ້ມູນ"));
    }
    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 3 / 2,
      ),
      itemCount: _products.length,
      itemBuilder: (context, index) {
        final product = _products[index];
        return Card(
          color: Colors.blueGrey.shade50,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(product.name,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text("ລາຄາ: ${product.price.toStringAsFixed(2)} ກີບ"),
                const SizedBox(height: 10),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteProduct(product.id),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ຈັດການຂໍ້ມູນສິນຄ້າ"),
        backgroundColor: Colors.green.shade900,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Container(color: Colors.blueGrey.shade100, child: _buildGrid()),
      floatingActionButton: FloatingActionButton(
        onPressed: _addProductDialog,
        backgroundColor: Colors.orangeAccent,
        child: const Icon(Icons.add_box),
      ),
    );
  }
}
