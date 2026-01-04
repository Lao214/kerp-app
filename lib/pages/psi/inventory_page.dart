import 'package:flutter/material.dart';
import '../../widgets/base_list_page.dart';

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseListPage<Map>(
      title: '库存实时查询',
      apiUrl: '/psi/inventory/list',
      itemBuilder: (context, item) {
        // item 里的字段对应后端 InventoryVO
        int qty = item['stockQuantity'] ?? 0;
        return Card(
          color: Colors.white,
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // 左侧图标
                Container(
                  width: 50, height: 50,
                  decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.inventory_2, color: Colors.blue),
                ),
                const SizedBox(width: 12),
                // 中间信息
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['productName'] ?? '未知商品',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text("${item['productCode']} | ${item['warehouseName']}",
                          style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                    ],
                  ),
                ),
                // 右侧数量
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text("$qty ${item['unit']}",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,
                            color: qty > 0 ? Colors.green : Colors.red)),
                    const Text("现存量", style: TextStyle(fontSize: 10, color: Colors.grey)),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }
}