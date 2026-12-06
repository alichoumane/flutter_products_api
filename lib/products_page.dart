import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'product.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  List<Product> allproducts = [];
  bool receivedData = false;
  TextEditingController limitController = TextEditingController(text: '5');

  void loadproducts() async {
    setState(() {
      receivedData = false;
    });
    try {
      int limit = int.parse(limitController.text);
      final url = Uri.parse('https://dummyjson.com/products?limit=$limit');
      final response = await http.get(url);
      print('HTTP Status: ${response.statusCode}');
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        final rows = result['products'] as List<dynamic>;
        print('Products received: ${rows.length}');
        allproducts.clear();
        for (int i = 0; i < rows.length; i++) {
          Product c = Product(
            rows[i]['id'],
            rows[i]['title'],
            (rows[i]['price'] as num).toDouble(),
          );
          allproducts.add(c);
        }
        print('Products added: ${allproducts.length}');
      }
    } catch (e) {
      print('ERROR: $e');
    }
    setState(() {
      receivedData = true;
    });
  }

  @override
  void initState() {
    super.initState();
    loadproducts();
  }

  @override
  void dispose() {
    limitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Info'),
        backgroundColor: Colors.blueAccent,
        actions: [
          SizedBox(
            width: 60,
            child: TextField(
              controller: limitController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                hintText: 'nb',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
          ),
          SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              loadproducts();
            },
            child: Text('load'),
          ),
          SizedBox(width: 8),
        ],
      ),
      body: receivedData
          ? ListView.builder(
              itemCount: allproducts.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(allproducts[index].title),
                  subtitle: Text('Price: ${allproducts[index].price}'),
                );
              },
            )
          : Center(child: CircularProgressIndicator()),
    );
  }
}
