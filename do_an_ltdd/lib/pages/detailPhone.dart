import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../cart_service.dart';
import 'image_viewer.dart'; // ✅ Thêm dòng này

class DetailPhonePage extends StatelessWidget {
  final DocumentSnapshot product;
  const DetailPhonePage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final data = product.data() as Map<String, dynamic>;
    final cartService = CartService();

    return Scaffold(
      body: Column(
        children: [
          // ✅ Ảnh lớn chiếm phần trên
          Expanded(
            flex: 4,
            child: Stack(
              children: [
                Hero(
                  tag: product.id,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ImageViewerPage(imageUrl: data['imageUrl']),
                        ),
                      );
                    },
                    child: data['imageUrl'] != null
                        ? (data['imageUrl'].toString().startsWith('http')
                            ? Image.network(
                                data['imageUrl'],
                                width: double.infinity,
                                fit: BoxFit.cover,
                              )
                            : Image.asset(
                                data['imageUrl'],
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ))
                        : Container(
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.image, size: 120),
                          ),
                  ),
                ),

                // ✅ Nút quay lại nổi trên ảnh
                Positioned(
                  top: 40,
                  left: 12,
                  child: CircleAvatar(
                    backgroundColor: Colors.black.withOpacity(0.5),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ✅ Thông tin + Nút mua hàng
          Expanded(
            flex: 6,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ✅ Tên sản phẩm
                  Text(
                    data['name'],
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold),
                   
                  ),
                  const SizedBox(height: 10),

                  // ✅ Giá sản phẩm
                  Text(
                    "${data['price']} VNĐ",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                    
                  ),
                  const SizedBox(height: 25),

                  // ✅ Mô tả đẹp hơn
                  Expanded(
                    child: SingleChildScrollView(
                      child: Text(
                        data['description'] ?? "Không có mô tả",
                        style: TextStyle(
                            fontSize: 16,
                            height: 1.5,
                            color: Colors.grey.shade700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ✅ Nút thêm giỏ hàng đẹp
                  SizedBox(
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () async {
                        await cartService.addToCart({
                          'id': product.id,
                          'name': data['name'],
                          'price': data['price'],
                          'imageUrl': data['imageUrl'],
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text("✅ Đã thêm vào giỏ hàng")),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        "Thêm vào giỏ hàng",
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
