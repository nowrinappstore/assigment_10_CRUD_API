import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:m_9/module_10/CRUD/utils/urls.dart';
import 'package:m_9/module_9/model/product_model.dart';

class ProductController {
  List<Data> products = [];

  // GET PRODUCT
  Future<void> getProduct() async {
    final response = await http.get(
      Uri.parse(Urls.readProductURL),
    );

    print(response.statusCode);
    print(response.body);

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);

      ProductModel model =
      ProductModel.fromJson(jsonResponse);

      products = model.data ?? [];
    }
  }

  // DELETE PRODUCT
  Future<bool> deleteProduct(String productID) async {
    final response = await http.get(
      Uri.parse(
        Urls.deleteProduct(productID),
      ),
    );

    print(response.statusCode);
    print(response.body);

    if (response.statusCode == 200) {
      await getProduct();
      return true;
    } else {
      return false;
    }
  }

  // CREATE PRODUCT
  Future<bool> createProduct(Data data) async {
    final response = await http.post(
      Uri.parse(Urls.createProductURL),

      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },

      body: jsonEncode({
        "ProductName": data.productName,
        "ProductCode": DateTime.now().millisecondsSinceEpoch,
        "Img": data.img,
        "Qty": data.qty,
        "UnitPrice": data.unitPrice,
        "TotalPrice": data.totalPrice,
      }),
    );

    print(response.statusCode);
    print(response.body);

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      await getProduct();
      return true;
    } else {
      return false;
    }
  }

  // UPDATE PRODUCT
  Future<bool> updateProduct(String productID, Data data) async {
    final response = await http.post(
      Uri.parse(
        Urls.updateProduct(productID),
      ),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "ProductName": data.productName,
        "ProductCode": data.productCode ??
            DateTime.now().millisecondsSinceEpoch,
        "Img": data.img,
        "Qty": data.qty,
        "UnitPrice": data.unitPrice,
        "TotalPrice": data.totalPrice,
      }),
    );

    print('UPDATE STATUS: ${response.statusCode}');
    print('UPDATE BODY: ${response.body}');

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      await getProduct();
      return true;
    } else {
      return false;
    }
  }
}