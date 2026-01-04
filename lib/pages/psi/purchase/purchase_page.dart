import 'package:flutter/material.dart';
import '../../../widgets/base_list_page.dart';

class PurchasePage extends StatelessWidget {
  const PurchasePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseListPage<Map>(
      title: '采购订单记录',
      apiUrl: '/psi/purchase/list', // 后端接口
      itemBuilder: (context, item) {
        // 状态处理
        int status = item['status'] ?? 0;
        // 假设状态码：0草稿, 1已审核, 2审批中(工作流)
        String statusText = status == 1 ? "已入库" : (status == 2 ? "审批中" : "草稿");
        Color statusColor = status == 1 ? Colors.green : (status == 2 ? Colors.orange : Colors.grey);

        return Card(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.orange[50], shape: BoxShape.circle),
                  child: const Icon(Icons.shopping_cart, color: Colors.orange, size: 20),
                ),
                title: Text(item['orderNo'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text("供应商ID: ${item['supplierId']}"), // 最好后端返回名称
                trailing: Chip(
                  label: Text(statusText, style: const TextStyle(fontSize: 10, color: Colors.white)),
                  backgroundColor: statusColor,
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("日期: ${item['orderDate']}", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                    // 采购是花钱，用橙色或黑色表示
                    Text("¥${item['totalAmount']}",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
              )
            ],
          ),
        );
      },
    );
  }
}