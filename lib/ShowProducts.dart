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
  static const String baseUrl = 'http://localhost:3000/api/Products'; // สำหรับ Android Emulator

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
}

// -------------------- Flutter Widget --------------------
class ShowProducts extends StatefulWidget {
  const ShowProducts({super.key});

  @override
  State<ShowProducts> createState() => _ShowProductsState();
}

class _ShowProductsState extends State<ShowProducts> {
  List<Product> products = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    try {
      final data = await ApiService.getProducts();
      setState(() {
        products = data;
        loading = false;
      });
    } catch (e) {
      print(e);
      setState(() => loading = false);
    }
  }

  Future<void> _addProductDialog() async {
    TextEditingController nameController = TextEditingController();
    TextEditingController priceController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("ເພີ່ມສິນຄ້າ"),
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
                  fetchProducts(); // รีโหลดข้อมูล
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      appBar: AppBar(title: const Text("ລາຍການສິນຄ້າ")),
      body: ListView.builder(
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return Card(
            margin: const EdgeInsets.all(8.0),
            child: ListTile(
              leading: const Icon(Icons.shopping_bag),
              title: Text(product.name),
              subtitle: Text("ລາຄາ: ${product.price.toStringAsFixed(2)} ກີບ"),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addProductDialog,
        child: const Icon(Icons.add_box),
      ),
    );
  }
}
