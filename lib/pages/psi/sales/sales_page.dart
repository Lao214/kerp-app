import 'package:flutter/material.dart';
import '../../../widgets/base_list_page.dart';

class SalesPage extends StatelessWidget {
  const SalesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseListPage<Map>(
      title: '销售订单记录',
      apiUrl: '/psi/sales/list',
      itemBuilder: (context, item) {
        int status = item['status'] ?? 0;
        String statusText = status == 1 ? "已出库" : (status == 2 ? "作废" : "草稿");
        Color statusColor = status == 1 ? Colors.green : Colors.grey;

        return Card(
          color: Colors.white,
          elevation: 0,
          child: Column(
            children: [
              ListTile(
                title: Text(item['orderNo'] ?? ''),
                subtitle: Text("日期: ${item['orderDate']}"),
                trailing: Chip(
                  label: Text(statusText, style: const TextStyle(fontSize: 10, color: Colors.white)),
                  backgroundColor: statusColor,
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("数量: ${item['totalQuantity']}", style: const TextStyle(fontWeight: FontWeight.w500)),
                    Text("金额: ¥${item['totalAmount']}",
                        style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 16)),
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