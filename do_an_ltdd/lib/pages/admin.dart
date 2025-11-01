import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // ===== Hiển thị dialog thêm / sửa =====
  void _showProductDialog(BuildContext context, {DocumentSnapshot? product}) {
    final data = product?.data() as Map<String, dynamic>?;

    final nameController =
        TextEditingController(text: data?['name'] ?? '');
    final priceController =
        TextEditingController(text: data?['price']?.toString() ?? '');
    final imageController =
        TextEditingController(text: data?['imageUrl'] ?? '');
    final descriptionController =
        TextEditingController(text: data?['description'] ?? '');
    final stockController =
        TextEditingController(text: data?['stock']?.toString() ?? '');
    final categoryController =
        TextEditingController(text: data?['category'] ?? '');
    final ratingController =
        TextEditingController(text: data?['rating']?.toString() ?? '');

    final isEditing = product != null;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? "Sửa sản phẩm" : "Thêm sản phẩm mới"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(nameController, "Tên sản phẩm"),
              _buildTextField(priceController, "Giá (VNĐ)", isNumber: true),
              _buildTextField(imageController, "Đường dẫn ảnh (URL)"),
              _buildTextField(descriptionController, "Mô tả"),
              _buildTextField(stockController, "Số lượng", isNumber: true),
              _buildTextField(categoryController, "Danh mục"),
              _buildTextField(ratingController, "Đánh giá (0-5)", isNumber: true),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text("Hủy"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: Text(isEditing ? "Cập nhật" : "Thêm"),
            onPressed: () async {
              final name = nameController.text.trim();
              final price = double.tryParse(priceController.text) ?? 0;
              final stock = int.tryParse(stockController.text) ?? 0;
              final rating = double.tryParse(ratingController.text) ?? 0;
              final category = categoryController.text.trim();
              final imageUrl = imageController.text.trim();

              if (name.isEmpty || price <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Vui lòng nhập thông tin hợp lệ")),
                );
                return;
              }

              final productData = {
                'name': name,
                'price': price,
                'imageUrl': imageUrl,
                'description': descriptionController.text.trim(),
                'stock': stock,
                'category': category,
                'rating': rating,
              };

              if (isEditing) {
                await product!.reference.update(productData);
              } else {
                productData['createdAt'] = DateTime.now().millisecondsSinceEpoch;
                await FirebaseFirestore.instance.collection('products').add(productData);
              }

              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  // ===== Xác nhận xóa sản phẩm =====
  void _confirmDelete(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Xóa sản phẩm"),
        content: const Text("Bạn có chắc chắn muốn xóa sản phẩm này không?"),
        actions: [
          TextButton(
            child: const Text("Hủy"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text("Xóa"),
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('products')
                  .doc(docId)
                  .delete();
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý sản phẩm'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showProductDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Ô tìm kiếm
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Tìm sản phẩm...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.trim().toLowerCase();
                });
              },
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('products')
                  .orderBy('name')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final filtered = snapshot.data!.docs.where((doc) {
                  final name =
                      doc['name'].toString().toLowerCase().trim();
                  return name.contains(_searchQuery);
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(
                      child: Text("Không tìm thấy sản phẩm nào"));
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    var p = filtered[index];
                    final img = p['imageUrl'] ?? '';

                    return ListTile(
                      leading: img.toString().contains('assets/')
                        ? Image.asset(
                            img,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          )
                        : Image.network(
                            img,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.broken_image),
                          ),

                      title: Text(p['name']),
                      subtitle: Text("${p['price']} VNĐ"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon:
                                const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () =>
                                _showProductDialog(context, product: p),
                          ),
                          IconButton(
                            icon:
                                const Icon(Icons.delete, color: Colors.red),
                            onPressed: () =>
                                _confirmDelete(context, p.id),
                          ),
                        ],
                      ),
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
