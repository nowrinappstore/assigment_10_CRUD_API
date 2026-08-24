import 'package:flutter/material.dart';
import 'package:m_9/module_10/CRUD/controller/product_controller.dart';
import 'package:m_9/module_9/model/product_model.dart';

class Crud extends StatefulWidget {
  const Crud({super.key});

  @override
  State<Crud> createState() => _CrudState();
}

class _CrudState extends State<Crud> {
  ProductController productController = ProductController();

  TextEditingController productNameController = TextEditingController();
  TextEditingController productIMGController = TextEditingController();
  TextEditingController productQTYController = TextEditingController();
  TextEditingController productUnitPriceController = TextEditingController();
  TextEditingController productTotalPriceController = TextEditingController();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    faceData();
  }

  @override
  void dispose() {
    productNameController.dispose();
    productIMGController.dispose();
    productQTYController.dispose();
    productUnitPriceController.dispose();
    productTotalPriceController.dispose();
    super.dispose();
  }

  // ================= GET =================

  Future<void> faceData() async {
    setState(() {
      isLoading = true;
    });

    try {
      await productController.getProduct();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  // ================= ADD / EDIT DIALOG =================

  void productDialog({Data? product}) {
    final bool isEdit = product != null;

    if (isEdit) {
      productNameController.text = product.productName ?? '';

      productIMGController.text = product.img ?? '';

      productQTYController.text = product.qty?.toString() ?? '';

      productUnitPriceController.text = product.unitPrice?.toString() ?? '';

      productTotalPriceController.text = product.totalPrice?.toString() ?? '';
    } else {
      productNameController.clear();
      productIMGController.clear();
      productQTYController.clear();
      productUnitPriceController.clear();
      productTotalPriceController.clear();
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        bool buttonLoading = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEdit ? 'Update Product' : 'Add Product'),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Product Name
                    TextField(
                      controller: productNameController,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Image
                    TextField(
                      controller: productIMGController,
                      decoration: const InputDecoration(
                        labelText: 'Image URL',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // QTY
                    TextField(
                      controller: productQTYController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'QTY',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Unit Price
                    TextField(
                      controller: productUnitPriceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Unit Price',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Total Price
                    TextField(
                      controller: productTotalPriceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Total Price',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: buttonLoading
                      ? null
                      : () {
                          Navigator.pop(dialogContext);
                        },
                  child: const Text('Cancel'),
                ),

                ElevatedButton(
                  onPressed: buttonLoading
                      ? null
                      : () async {
                          // Validation
                          if (productNameController.text.trim().isEmpty ||
                              productIMGController.text.trim().isEmpty ||
                              productQTYController.text.trim().isEmpty ||
                              productUnitPriceController.text.trim().isEmpty ||
                              productTotalPriceController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please fill all fields'),
                              ),
                            );

                            return;
                          }

                          setDialogState(() {
                            buttonLoading = true;
                          });

                          try {
                            final data = Data(
                              productName: productNameController.text.trim(),

                              img: productIMGController.text.trim(),

                              qty: int.tryParse(
                                productQTYController.text.trim(),
                              ),

                              unitPrice: int.tryParse(
                                productUnitPriceController.text.trim(),
                              ),

                              totalPrice: int.tryParse(
                                productTotalPriceController.text.trim(),
                              ),
                            );

                            bool result;

                            // ================= UPDATE =================

                            if (isEdit) {
                              result = await productController.updateProduct(
                                product.sId.toString(),
                                data,
                              );
                            }
                            // ================= CREATE =================
                            else {
                              result = await productController.createProduct(
                                data,
                              );
                            }

                            if (result) {
                              Navigator.pop(dialogContext);

                              await faceData();

                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isEdit
                                          ? 'Product Updated'
                                          : 'Product Created',
                                    ),
                                  ),
                                );
                              }
                            } else {
                              setDialogState(() {
                                buttonLoading = false;
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Something went wrong'),
                                ),
                              );
                            }
                          } catch (e) {
                            setDialogState(() {
                              buttonLoading = false;
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        },
                  child: buttonLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isEdit ? 'Update' : 'Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ================= DELETE =================

  Future<void> deleteProduct(Data product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Product'),
          content: Text(
            'Are you sure you want to delete '
            '${product.productName}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      final result = await productController.deleteProduct(
        product.sId.toString(),
      );

      if (result) {
        await faceData();

        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Product Deleted')));
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Delete Failed')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        backgroundColor: Colors.blue,
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : productController.products.isEmpty
          ? const Center(
              child: Text('No Products Found', style: TextStyle(fontSize: 18)),
            )
          : RefreshIndicator(
              onRefresh: faceData,
              child: GridView.builder(
                padding: const EdgeInsets.all(10),

                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.68,
                ),

                itemCount: productController.products.length,

                itemBuilder: (context, index) {
                  final product = productController.products[index];

                  return Card(
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          // Image
                          SizedBox(
                            height: 155,
                            width: double.infinity,
                            child: Image.network(
                              product.img.toString(),
                              fit: BoxFit.contain,

                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.image_not_supported,
                                  size: 60,
                                );
                              },
                            ),
                          ),

                          const SizedBox(height: 5),

                          // Name
                          Text(
                            product.productName.toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          // Price
                          Text('Price: ${product.unitPrice}'),

                          const Spacer(),

                          // Buttons
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              // EDIT
                              IconButton(
                                onPressed: () {
                                  productDialog();
                                },
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.orange,
                                ),
                              ),

                              // DELETE
                              IconButton(
                                onPressed: () {
                                  deleteProduct(product);
                                },
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {productDialog();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
